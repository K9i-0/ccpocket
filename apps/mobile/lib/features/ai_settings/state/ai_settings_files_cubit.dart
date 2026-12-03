import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../models/messages.dart';
import '../../../services/bridge_service.dart';
import 'ai_settings_files_state.dart';

/// Loads the global AI settings files the connected Bridge lets the app edit.
///
/// The answer is matched by `requestId`. The request is not replayed after a
/// reconnect; a pending one fails when the connection drops.
class AiSettingsFilesCubit extends Cubit<AiSettingsFilesState> {
  static const requestTimeout = Duration(seconds: 20);

  final BridgeService bridge;
  final Duration timeout;
  String? _requestId;
  Timer? _timer;
  late final StreamSubscription<ServerMessage> _sub;
  late final StreamSubscription<BridgeConnectionState> _connectionSub;

  AiSettingsFilesCubit({required this.bridge, this.timeout = requestTimeout})
    : super(const AiSettingsFilesState()) {
    _sub = bridge.messages.listen(_onMessage);
    _connectionSub = bridge.connectionStatus.listen((status) {
      if (status == BridgeConnectionState.connected ||
          status == BridgeConnectionState.connecting) {
        return;
      }
      _fail(AiSettingsFilesFailure.disconnected);
    });
    load();
  }

  void load() {
    _timer?.cancel();
    emit(state.copyWith(loading: true, failure: null, failureMessage: ''));
    if (!bridge.isConnected) {
      _requestId = null;
      emit(
        state.copyWith(
          loading: false,
          failure: AiSettingsFilesFailure.disconnected,
        ),
      );
      return;
    }
    _requestId = bridge.requestAiSettingsList();
    _timer = Timer(timeout, () => _fail(AiSettingsFilesFailure.timeout));
  }

  void _onMessage(ServerMessage message) {
    switch (message) {
      case ErrorMessage(
        errorCode: 'unsupported_message',
        message: 'list_ai_settings',
      ):
        // An older Bridge names the message type and echoes no requestId.
        _fail(AiSettingsFilesFailure.unsupported);
      case ErrorMessage(:final requestId?, message: final text)
          when requestId == _requestId:
        _fail(AiSettingsFilesFailure.failed, text);
      case AiSettingsListMessage(:final requestId, :final error?)
          when requestId == _requestId:
        _fail(AiSettingsFilesFailure.failed, error);
      case AiSettingsListMessage(:final requestId, :final roots)
          when requestId == _requestId:
        _timer?.cancel();
        _requestId = null;
        emit(state.copyWith(loading: false, roots: roots, failure: null));
      default:
    }
  }

  void _fail(AiSettingsFilesFailure failure, [String message = '']) {
    if (_requestId == null) return;
    _timer?.cancel();
    _requestId = null;
    if (isClosed) return;
    emit(
      state.copyWith(loading: false, failure: failure, failureMessage: message),
    );
  }

  @override
  Future<void> close() async {
    await _sub.cancel();
    await _connectionSub.cancel();
    _timer?.cancel();
    return super.close();
  }
}
