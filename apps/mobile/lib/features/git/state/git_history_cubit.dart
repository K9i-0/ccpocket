import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../models/messages.dart';
import '../../../services/bridge_service.dart';
import 'git_history_state.dart';

const _disconnected = GitHistoryFailure(
  kind: GitHistoryFailureKind.disconnected,
);
const _timedOut = GitHistoryFailure(kind: GitHistoryFailureKind.timeout);
const _unsupported = GitHistoryFailure(kind: GitHistoryFailureKind.unsupported);

/// One request waiting for its answer.
///
/// Every request carries a `requestId` and a result is applied only when it
/// echoes that id and this project's path (`docs/request-correlation.md`).
/// The Bridge does not replay these reads after a reconnect, so a request
/// pending on a lost transport fails at once.
class _Pending {
  final String requestId;
  final Timer timer;

  _Pending(this.requestId, this.timer);
}

/// Shared request bookkeeping of the two history cubits.
abstract class _GitHistoryRequestCubit<S> extends Cubit<S> {
  static const requestTimeout = Duration(seconds: 30);

  final BridgeService bridge;
  final String projectPath;
  final Duration _timeout;
  _Pending? _pending;
  late final StreamSubscription<ServerMessage> _sub;
  late final StreamSubscription<BridgeConnectionState> _connectionSub;

  _GitHistoryRequestCubit(
    super.initialState, {
    required this.bridge,
    required this.projectPath,
    Duration timeout = requestTimeout,
  }) : _timeout = timeout {
    _sub = bridge.messages.listen(_onMessage);
    _connectionSub = bridge.connectionStatus.listen((status) {
      if (status == BridgeConnectionState.connected ||
          status == BridgeConnectionState.connecting) {
        return;
      }
      _failPending(_disconnected);
    });
  }

  /// The wire type an older Bridge names in its `unsupported_message` error.
  String get messageType;

  void onFailure(GitHistoryFailure failure);

  bool get hasPending => _pending != null;

  /// Registers [requestId] as the only request whose answer is accepted.
  void track(String requestId) {
    _pending?.timer.cancel();
    _pending = _Pending(
      requestId,
      Timer(_timeout, () => _failPending(_timedOut)),
    );
    if (!bridge.isConnected) _failPending(_disconnected);
  }

  /// Whether [message] answers the pending request; clears it when it does.
  bool accept(ProjectCorrelatedMessage message) {
    final pending = _pending;
    if (pending == null ||
        message.requestId != pending.requestId ||
        message.projectPath != projectPath) {
      return false;
    }
    pending.timer.cancel();
    _pending = null;
    return true;
  }

  void onResult(ServerMessage message);

  void _onMessage(ServerMessage message) {
    switch (message) {
      case ErrorMessage(errorCode: 'unsupported_message', message: final type)
          when type == messageType:
        // An older Bridge names the message type and echoes no requestId.
        _failPending(_unsupported);
      case ErrorMessage(:final requestId?, message: final text)
          when requestId == _pending?.requestId:
        _failPending(
          GitHistoryFailure(kind: GitHistoryFailureKind.failed, message: text),
        );
      default:
        onResult(message);
    }
  }

  void _failPending(GitHistoryFailure failure) {
    final pending = _pending;
    if (pending == null) return;
    pending.timer.cancel();
    _pending = null;
    if (!isClosed) onFailure(failure);
  }

  @override
  Future<void> close() async {
    await _sub.cancel();
    await _connectionSub.cancel();
    _pending?.timer.cancel();
    _pending = null;
    return super.close();
  }
}

/// Commit history of one project.
class GitHistoryCubit extends _GitHistoryRequestCubit<GitHistoryState> {
  static const defaultPageSize = 50;

  final int pageSize;

  GitHistoryCubit({
    required super.bridge,
    required super.projectPath,
    this.pageSize = defaultPageSize,
    super.timeout,
  }) : super(const GitHistoryState()) {
    refresh();
  }

  @override
  String get messageType => 'git_log';

  /// Reloads from the newest commit, replacing any request in flight.
  void refresh() {
    emit(state.copyWith(loading: true, loadingMore: false, failure: null));
    track(bridge.requestGitLog(projectPath: projectPath, limit: pageSize));
  }

  /// Appends the next older page.
  void loadMore() {
    if (!state.loaded || !state.hasMore || hasPending) return;
    emit(state.copyWith(loadingMore: true, failure: null));
    track(
      bridge.requestGitLog(
        projectPath: projectPath,
        limit: pageSize,
        skip: state.commits.length,
      ),
    );
  }

  @override
  void onResult(ServerMessage message) {
    if (message is! GitLogResultMessage || !accept(message)) return;
    final error = message.error;
    if (error != null) {
      onFailure(
        GitHistoryFailure(
          kind: GitHistoryFailureKind.fromCode(message.errorCode),
          message: error,
        ),
      );
      return;
    }
    // New commits may have shifted the offsets since the first page, so a
    // commit already listed is not added twice.
    final known = message.skip == 0
        ? const <String>{}
        : {for (final commit in state.commits) commit.hash};
    emit(
      state.copyWith(
        loading: false,
        loadingMore: false,
        loaded: true,
        commits: [
          if (message.skip > 0) ...state.commits,
          for (final commit in message.commits)
            if (!known.contains(commit.hash)) commit,
        ],
        hasMore: message.hasMore,
        failure: null,
      ),
    );
  }

  @override
  void onFailure(GitHistoryFailure failure) => emit(
    state.copyWith(loading: false, loadingMore: false, failure: failure),
  );
}

/// The diff of one commit.
class GitCommitDiffCubit extends _GitHistoryRequestCubit<GitCommitDiffState> {
  final String commit;

  GitCommitDiffCubit({
    required super.bridge,
    required super.projectPath,
    required this.commit,
    super.timeout,
  }) : super(const GitCommitDiffState()) {
    load();
  }

  @override
  String get messageType => 'git_commit_diff';

  void load() {
    emit(const GitCommitDiffState());
    track(
      bridge.requestGitCommitDiff(projectPath: projectPath, commit: commit),
    );
  }

  @override
  void onResult(ServerMessage message) {
    if (message is! GitCommitDiffResultMessage || !accept(message)) return;
    final error = message.error;
    if (error != null) {
      onFailure(
        GitHistoryFailure(
          kind: GitHistoryFailureKind.fromCode(message.errorCode),
          message: error,
        ),
      );
      return;
    }
    emit(GitCommitDiffState(loading: false, diff: message.diff));
  }

  @override
  void onFailure(GitHistoryFailure failure) =>
      emit(GitCommitDiffState(loading: false, failure: failure));
}
