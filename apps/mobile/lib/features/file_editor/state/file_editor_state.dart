import 'package:freezed_annotation/freezed_annotation.dart';

part 'file_editor_state.freezed.dart';

/// Why the editor could not load or save a file.
enum FileEditorFailureKind {
  /// The connected Bridge predates `read_file_for_edit` / `write_file`.
  unsupported,

  /// The file is outside what this Bridge lets the app write.
  notAllowed,

  /// The file is read-only (or hard-linked) on the Bridge's machine.
  readOnly,

  /// The file is larger than the Bridge edits.
  tooLarge,

  /// The file is binary or not UTF-8.
  notText,

  /// The Bridge did not answer in time.
  timeout,

  /// The Bridge connection was lost before an answer arrived.
  disconnected,

  /// Any other failure; see [FileEditorFailure.message].
  failed;

  static FileEditorFailureKind fromCode(String? code) => switch (code) {
    'file_edit_not_allowed' => FileEditorFailureKind.notAllowed,
    'file_edit_read_only' => FileEditorFailureKind.readOnly,
    'file_edit_too_large' => FileEditorFailureKind.tooLarge,
    'file_edit_not_text' => FileEditorFailureKind.notText,
    _ => FileEditorFailureKind.failed,
  };
}

@freezed
abstract class FileEditorFailure with _$FileEditorFailure {
  const factory FileEditorFailure({
    required FileEditorFailureKind kind,
    @Default('') String message,
  }) = _FileEditorFailure;
}

/// One file open in the editor.
///
/// The text being typed lives in the screen's controller; this holds what is
/// on disk as far as the app knows.
@freezed
abstract class FileEditorState with _$FileEditorState {
  const FileEditorState._();

  const factory FileEditorState({
    @Default(true) bool loading,
    @Default(false) bool saving,

    /// Text as last loaded or saved, with `\n` line ends when [crlf] is set.
    String? baseText,

    /// Hash of the bytes on disk that [baseText] came from.
    String? baseSha256,

    /// The file uses CRLF line ends; they are restored when saving.
    @Default(false) bool crlf,

    /// Bumped on every load, so the screen replaces the typed text.
    @Default(0) int loadCount,

    /// Bumped on every successful save.
    @Default(0) int saveCount,

    /// A save was sent at least once. Its answer may have been lost, so the
    /// file may have changed even when [saveCount] is still 0.
    @Default(false) bool saveAttempted,
    FileEditorFailure? loadFailure,
    FileEditorFailure? saveFailure,

    /// Hash on disk when a save was refused because the file had changed.
    String? conflictSha256,
  }) = _FileEditorState;

  bool get canEdit => baseText != null && baseSha256 != null;
}
