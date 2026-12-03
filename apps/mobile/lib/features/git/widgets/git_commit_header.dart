import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/messages.dart';
import 'git_commit_tile.dart';

/// Full message and metadata of the commit whose diff is shown below.
class GitCommitHeader extends StatelessWidget {
  final GitLogCommit commit;

  const GitCommitHeader({super.key, required this.commit});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);
    final authoredAt = commit.authoredAt;
    final localizations = MaterialLocalizations.of(context);
    final meta = [
      commit.authorName,
      if (authoredAt != null)
        '${localizations.formatShortDate(authoredAt)} '
            '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(authoredAt))}',
    ].where((part) => part.isNotEmpty).join(' · ');
    return Material(
      color: cs.surface,
      child: Container(
        key: const ValueKey('git_commit_header'),
        constraints: const BoxConstraints(maxHeight: 220),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: cs.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: SelectableText(
                  commit.subject,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (commit.body.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6, right: 8),
                  child: SelectableText(
                    commit.body,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              if (commit.refs.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8, right: 8),
                  child: GitCommitRefChips(refs: commit.refs),
                ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    key: const ValueKey('git_commit_copy_hash_button'),
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: commit.hash));
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(l.copied)));
                    },
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      foregroundColor: cs.onSurfaceVariant,
                    ),
                    icon: const Icon(Icons.copy, size: 14),
                    label: Tooltip(
                      message: l.gitHistoryCopyHash,
                      child: Text(
                        commit.shortHash,
                        style: const TextStyle(fontFamily: 'monospace'),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
