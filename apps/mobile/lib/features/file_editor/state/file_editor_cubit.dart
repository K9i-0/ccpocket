import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../models/messages.dart';
import '../../../services/bridge_service.dart';
import 'file_editor_state.dart';

const _disconnected = FileEditorFailure(
  kind: FileEditorFailureKind.disconnected,
);
const _timedOut = FileEditorFailure(kind: FileEditorFailureKind.timeout);
const _unsupported = FileEditorFailure(kind: FileEditorFailureKind.unsupported);

class _Pending {
  final String requestId;
  final bool isSave;
  final Timer timer;

  /// Text of a save, as shown in the editor (`\n` line ends).
  final String? text;

  _Pending(this.requestId, this.timer, {required this.isSave, this.text});
}

/// Whether every line of [content] ends in CRLF, so that editing it with `\n`
/// and restoring `\r\n` on save changes nothing else.
bool usesCrlfLineEnds(String content) {
  final crlf = '\r\n'.allMatches(content).length;
  return crlf > 0 &&
      crlf == '\n'.allMatches(content).length &&
      crlf == '\r'.allMatches(content).length;
}

/// Loads one file for editing and saves it back.
///
/// Requests are correlated by `requestId` and project path
/// (`docs/request-correlation.md`). Neither request is replayed after a
/// reconnect: a pending one fails when the connection drops. A save that
/// timed out may still have been written; saving the same text again
/// succeeds either way.
class FileEditorCubit extends Cubit<FileEditorState> {
  static const requestTimeout = Duration(seconds: 30);

  final BridgeService bridge;
  final String projectPath;
  final String filePath;

  /// [projectPath] is a global AI settings folder, not a project.
  final bool aiSettings;
  final Duration _timeout;
  _Pending? _pending;
  late final StreamSubscription<ServerMessage> _sub;
  late final StreamSubscription<BridgeConnectionState> _connectionSub;

  FileEditorCubit({
    required this.bridge,
    required this.projectPath,
    required this.filePath,
    this.aiSettings = false,
    Duration timeout = requestTimeout,
  }) : _timeout = timeout,
       super(const FileEditorState()) {
    _sub = bridge.messages.listen(_onMessage);
    _connectionSub = bridge.connectionStatus.listen((status) {
      if (status == BridgeConnectionState.connected ||
          status == BridgeConnectionState.connecting) {
        return;
      }
      _fail(_disconnected);
    });
    load();
  }

  /// (Re)loads the file from disk, replacing whatever was loaded before.
  void load() {
    emit(
      state.copyWith(
        loading: true,
        saving: false,
        loadFailure: null,
        saveFailure: null,
        conflictSha256: null,
      ),
    );
    _track(
      bridge.requestFileForEdit(
        projectPath: projectPath,
        filePath: filePath,
        aiSettings: aiSettings,
      ),
      isSave: false,
    );
  }

  /// Saves [text] if the file on disk is still the one that was loaded.
  void save(String text) => _save(text, state.baseSha256);

  /// Saves [text] over the version that caused the conflict.
  void overwrite(String text) => _save(text, state.conflictSha256);

  void dismissConflict() => emit(state.copyWith(conflictSha256: null));

  void _save(String text, String? baseSha256) {
    if (baseSha256 == null || state.saving || state.loading) return;
    emit(
      state.copyWith(
        saving: true,
        saveAttempted: true,
        saveFailure: null,
        conflictSha256: null,
      ),
    );
    _track(
      bridge.requestWriteFile(
        projectPath: projectPath,
        filePath: filePath,
        // Pasted text may bring its own CRLF; settle on LF before restoring.
        content: state.crlf
            ? text.replaceAll('\r\n', '\n').replaceAll('\n', '\r\n')
            : text,
        baseSha256: baseSha256,
        aiSettings: aiSettings,
      ),
      isSave: true,
      text: text,
    );
  }

  void _track(String requestId, {required bool isSave, String? text}) {
    _pending?.timer.cancel();
    _pending = _Pending(
      requestId,
      Timer(_timeout, () => _fail(_timedOut)),
      isSave: isSave,
      text: text,
    );
    if (!bridge.isConnected) _fail(_disconnected);
  }

  _Pending? _take(ProjectCorrelatedMessage message) {
    final pending = _pending;
    if (pending == null ||
        message.requestId != pending.requestId ||
        message.projectPath != projectPath) {
      return null;
    }
    pending.timer.cancel();
    _pending = null;
    return pending;
  }

  void _onMessage(ServerMessage message) {
    switch (message) {
      case ErrorMessage(errorCode: 'unsupported_message', message: final type)
          when type == 'read_file_for_edit' || type == 'write_file':
        // An older Bridge names the message type and echoes no requestId.
        _fail(_unsupported);
      case ErrorMessage(:final requestId?, message: final text)
          when requestId == _pending?.requestId:
        _fail(
          FileEditorFailure(kind: FileEditorFailureKind.failed, message: text),
        );
      case FileEditContentMessage():
        if (_take(message) == null) return;
        final sha256 = message.sha256;
        if (message.error != null || sha256 == null) {
          emit(
            state.copyWith(
              loading: false,
              loadFailure: FileEditorFailure(
                kind: FileEditorFailureKind.fromCode(message.errorCode),
                message: message.error ?? '',
              ),
            ),
          );
          return;
        }
        final crlf = usesCrlfLineEnds(message.content);
        emit(
          state.copyWith(
            loading: false,
            baseText: crlf
                ? message.content.replaceAll('\r\n', '\n')
                : message.content,
            baseSha256: sha256,
            crlf: crlf,
            loadCount: state.loadCount + 1,
            loadFailure: null,
          ),
        );
      case WriteFileResultMessage():
        final pending = _take(message);
        if (pending == null) return;
        final sha256 = message.sha256;
        if (message.errorCode == 'file_write_conflict' &&
            message.currentSha256 != null) {
          emit(
            state.copyWith(
              saving: false,
              conflictSha256: message.currentSha256,
            ),
          );
        } else if (message.error != null || sha256 == null) {
          emit(
            state.copyWith(
              saving: false,
              saveFailure: FileEditorFailure(
                kind: FileEditorFailureKind.fromCode(message.errorCode),
                message: message.error ?? '',
              ),
            ),
          );
        } else {
          emit(
            state.copyWith(
              saving: false,
              baseText: pending.text,
              baseSha256: sha256,
              saveCount: state.saveCount + 1,
            ),
          );
        }
      default:
    }
  }

  void _fail(FileEditorFailure failure) {
    final pending = _pending;
    if (pending == null) return;
    pending.timer.cancel();
    _pending = null;
    if (isClosed) return;
    emit(
      pending.isSave
          ? state.copyWith(saving: false, saveFailure: failure)
          : state.copyWith(loading: false, loadFailure: failure),
    );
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
