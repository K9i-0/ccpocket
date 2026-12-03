import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../models/messages.dart';

part 'git_history_state.freezed.dart';

/// Why a commit history request could not be answered.
enum GitHistoryFailureKind {
  /// The connected Bridge predates `git_log` / `git_commit_diff`.
  unsupported,

  /// The project is not a git repository.
  notGit,

  /// The commit's diff exceeds what the Bridge sends.
  tooLarge,

  /// The Bridge did not answer in time.
  timeout,

  /// The Bridge connection was lost before an answer arrived.
  disconnected,

  /// Any other failure; see [GitHistoryFailure.message].
  failed;

  static GitHistoryFailureKind fromCode(String? code) => switch (code) {
    'git_not_available' => GitHistoryFailureKind.notGit,
    'diff_too_large' => GitHistoryFailureKind.tooLarge,
    _ => GitHistoryFailureKind.failed,
  };
}

@freezed
abstract class GitHistoryFailure with _$GitHistoryFailure {
  const factory GitHistoryFailure({
    required GitHistoryFailureKind kind,
    @Default('') String message,
  }) = _GitHistoryFailure;
}

/// Commits of one project, newest first, loaded page by page.
@freezed
abstract class GitHistoryState with _$GitHistoryState {
  const factory GitHistoryState({
    /// The first page is being (re)loaded.
    @Default(false) bool loading,

    /// An older page is being appended.
    @Default(false) bool loadingMore,

    /// A successful first page has been applied at least once.
    @Default(false) bool loaded,
    @Default([]) List<GitLogCommit> commits,
    @Default(false) bool hasMore,

    /// Failure of the latest request. The loaded commits stay visible.
    GitHistoryFailure? failure,
  }) = _GitHistoryState;
}

/// The diff of one commit.
@freezed
abstract class GitCommitDiffState with _$GitCommitDiffState {
  const factory GitCommitDiffState({
    @Default(true) bool loading,

    /// Unified diff; null until loaded.
    String? diff,
    GitHistoryFailure? failure,
  }) = _GitCommitDiffState;
}
