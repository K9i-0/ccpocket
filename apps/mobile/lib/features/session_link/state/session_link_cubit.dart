import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../models/messages.dart';
import '../../../services/bridge_service.dart';
import '../../session_list/services/session_resume_coordinator.dart';
import 'session_link_state.dart';

class SessionLinkCubit extends Cubit<SessionLinkState> {
  SessionLinkCubit({
    required BridgeService bridge,
    required String sourceSessionId,
    required String provider,
    String? fallbackSessionId,
    SessionResumeCoordinator? resumeCoordinator,
    String? resumeRequestId,
  }) : _bridge = bridge,
       _sourceSessionId = sourceSessionId,
       _provider = provider,
       _fallbackSessionId = fallbackSessionId,
       _resumeRequestId =
           resumeRequestId ??
           'session-link-${DateTime.now().microsecondsSinceEpoch}',
       _resumeCoordinator =
           resumeCoordinator ?? SessionResumeCoordinator(bridge: bridge),
       super(const SessionLinkState.resolving());

  final BridgeService _bridge;
  final String _sourceSessionId;
  final String _provider;

  /// The provider's own id for the session. The Bridge forgets its runtime id
  /// once the session ends or the Bridge restarts; this one still finds the
  /// session among the recent ones.
  final String? _fallbackSessionId;
  final String _resumeRequestId;
  final SessionResumeCoordinator _resumeCoordinator;
  StreamSubscription<ServerMessage>? _resumeSubscription;
  bool _started = false;
  String? _resumeGitBranch;

  Future<void> resolve() async {
    if (_started) return;
    _started = true;
    if (await _resolve(_sourceSessionId)) return;
    final fallback = _fallbackSessionId;
    if (fallback != null &&
        fallback.isNotEmpty &&
        fallback != _sourceSessionId &&
        await _resolve(fallback)) {
      return;
    }
    if (isClosed) return;
    emit(const SessionLinkState.unavailable());
  }

  /// Whether [sessionId] led somewhere. False means the Bridge answered that
  /// it does not know the session, so another id is worth trying.
  Future<bool> _resolve(String sessionId) async {
    final result = await _bridge.resolveSessionLink(
      sessionId,
      provider: _provider,
    );
    if (isClosed) return true;
    if (result.support == SessionLinkResolveSupport.unsupported) {
      emit(const SessionLinkState.openLegacy());
      return true;
    }
    if (result.support == SessionLinkResolveSupport.unavailable) {
      // No answer from the Bridge: another id would not get one either.
      emit(const SessionLinkState.unavailable());
      return true;
    }

    final resolution = result.resolution;
    if (resolution == null) return false;
    switch (resolution.status) {
      case SessionLinkResolutionStatus.live:
        final bridgeSessionId = resolution.bridgeSessionId;
        if (bridgeSessionId == null || bridgeSessionId.isEmpty) return false;
        emit(
          SessionLinkState.openLive(
            bridgeSessionId: bridgeSessionId,
            provider: resolution.provider ?? _provider,
          ),
        );
        return true;
      case SessionLinkResolutionStatus.recent:
        final recentSession = resolution.recentSession;
        if (recentSession == null) return false;
        await _resume(recentSession);
        return true;
      case SessionLinkResolutionStatus.unavailable:
        return false;
    }
  }

  Future<void> _resume(RecentSession session) async {
    await _resumeSubscription?.cancel();
    _resumeSubscription = _bridge.messages.listen(_handleResumeMessage);
    emit(const SessionLinkState.resuming());
    final dispatch = await _resumeCoordinator.resume(
      session,
      resumeRequestId: _resumeRequestId,
    );
    if (isClosed) return;
    _resumeGitBranch = dispatch.gitBranch;
    if (dispatch.disposition == SessionResumeDisposition.alreadyQueued) {
      await _cancelResumeSubscription();
      emit(const SessionLinkState.unavailable());
    }
  }

  void _handleResumeMessage(ServerMessage message) {
    if (isClosed || message is! SystemMessage) return;
    if (message.resumeRequestId != _resumeRequestId) return;
    if (message.subtype == 'session_created' && message.sessionId != null) {
      unawaited(_cancelResumeSubscription());
      emit(
        SessionLinkState.openResumed(
          session: message,
          gitBranch: _resumeGitBranch,
        ),
      );
      return;
    }
    if (message.subtype == 'session_resume_failed') {
      unawaited(_cancelResumeSubscription());
      emit(const SessionLinkState.unavailable());
    }
  }

  Future<void> _cancelResumeSubscription() async {
    await _resumeSubscription?.cancel();
    _resumeSubscription = null;
  }

  @override
  Future<void> close() async {
    await _cancelResumeSubscription();
    return super.close();
  }
}
