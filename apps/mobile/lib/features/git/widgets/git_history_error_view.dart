import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../state/git_history_state.dart';

/// Explains why commit history is unavailable.
///
/// An older Bridge (`unsupported`) is handled here, inside the screen that
/// waits for the response, instead of through the chat's unsupported-message
/// notices.
class GitHistoryErrorView extends StatelessWidget {
  final GitHistoryFailure failure;
  final VoidCallback? onRetry;

  const GitHistoryErrorView({super.key, required this.failure, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final (icon, title, body) = switch (failure.kind) {
      GitHistoryFailureKind.unsupported => (
        Icons.system_update_alt,
        l.githubErrorUnsupportedTitle,
        l.gitHistoryErrorUnsupportedBody,
      ),
      GitHistoryFailureKind.timeout || GitHistoryFailureKind.disconnected => (
        Icons.cloud_off,
        l.gitHistoryErrorTitle,
        l.githubErrorTimeoutBody,
      ),
      GitHistoryFailureKind.tooLarge => (
        Icons.unfold_more,
        l.gitHistoryErrorTitle,
        l.gitHistoryErrorTooLargeBody,
      ),
      GitHistoryFailureKind.notGit => (
        Icons.info_outline,
        l.gitHistoryErrorTitle,
        failure.message,
      ),
      GitHistoryFailureKind.failed => (
        Icons.error_outline,
        l.gitHistoryErrorTitle,
        failure.message,
      ),
    };
    final canRetry =
        onRetry != null &&
        failure.kind != GitHistoryFailureKind.unsupported &&
        failure.kind != GitHistoryFailureKind.tooLarge &&
        failure.kind != GitHistoryFailureKind.notGit;
    return Center(
      child: SingleChildScrollView(
        key: ValueKey('git_history_error_${failure.kind.name}'),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: colorScheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            if (body.isNotEmpty) ...[
              const SizedBox(height: 8),
              SelectableText(
                body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (canRetry) ...[
              const SizedBox(height: 16),
              FilledButton.tonal(
                key: const ValueKey('git_history_retry_button'),
                onPressed: onRetry,
                child: Text(l.retry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
