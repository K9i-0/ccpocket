import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/messages.dart';

/// Relative time for commit rows; falls back to a short date after a month.
String gitCommitRelativeTime(BuildContext context, DateTime? time) {
  if (time == null) return '';
  final l = AppLocalizations.of(context);
  final diff = DateTime.now().difference(time);
  if (diff.inMinutes < 1) return l.justNow;
  if (diff.inMinutes < 60) return l.minutesAgo(diff.inMinutes);
  if (diff.inHours < 24) return l.hoursAgo(diff.inHours);
  if (diff.inDays < 30) return l.daysAgo(diff.inDays);
  return MaterialLocalizations.of(context).formatShortDate(time);
}

/// One commit row: subject, then refs, author, age and short hash.
class GitCommitTile extends StatelessWidget {
  final GitLogCommit commit;
  final VoidCallback onTap;

  const GitCommitTile({super.key, required this.commit, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final meta = [
      commit.authorName,
      gitCommitRelativeTime(context, commit.authoredAt),
    ].where((part) => part.isNotEmpty).join(' · ');
    return InkWell(
      key: ValueKey('git_commit_${commit.shortHash}'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              commit.subject,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (commit.refs.isNotEmpty) ...[
              const SizedBox(height: 6),
              GitCommitRefChips(refs: commit.refs),
            ],
            const SizedBox(height: 4),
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
                const SizedBox(width: 8),
                if (commit.isMerge) ...[
                  Icon(Icons.merge, size: 14, color: cs.onSurfaceVariant),
                  const SizedBox(width: 4),
                ],
                Text(
                  commit.shortHash,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Branch and tag names pointing at a commit.
class GitCommitRefChips extends StatelessWidget {
  final List<String> refs;

  const GitCommitRefChips({super.key, required this.refs});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [for (final ref in refs) _GitCommitRefChip(ref: ref)],
    );
  }
}

class _GitCommitRefChip extends StatelessWidget {
  final String ref;

  const _GitCommitRefChip({required this.ref});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isHead = ref.startsWith('HEAD');
    final isTag = ref.startsWith('tag: ');
    final label = isTag ? ref.substring(5) : ref.replaceFirst('HEAD -> ', '');
    final (background, foreground) = isHead
        ? (cs.primaryContainer, cs.onPrimaryContainer)
        : isTag
        ? (cs.tertiaryContainer, cs.onTertiaryContainer)
        : (cs.surfaceContainerHighest, cs.onSurfaceVariant);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isTag ? Icons.sell_outlined : Icons.commit,
            size: 11,
            color: foreground,
          ),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
