import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../models/messages.dart';

part 'ai_settings_files_state.freezed.dart';

/// Why the list of AI settings files could not be loaded.
enum AiSettingsFilesFailure {
  /// The connected Bridge predates `list_ai_settings`.
  unsupported,

  /// No Bridge is connected, or the connection was lost.
  disconnected,

  /// The Bridge did not answer in time.
  timeout,

  /// Any other failure; see [AiSettingsFilesState.failureMessage].
  failed,
}

@freezed
abstract class AiSettingsFilesState with _$AiSettingsFilesState {
  const factory AiSettingsFilesState({
    @Default(true) bool loading,
    @Default([]) List<AiSettingsRoot> roots,
    AiSettingsFilesFailure? failure,
    @Default('') String failureMessage,
  }) = _AiSettingsFilesState;
}
