import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../models/messages.dart';
import '../../theme/app_theme.dart';
import '../../theme/provider_style.dart';

/// Whether [branch] is a standard default branch name that can be omitted from
/// compact session card footers when not running inside a worktree.
bool isDefaultGitBranch(String branch) {
  final normalized = branch.trim();
  return normalized.isEmpty || normalized == 'main' || normalized == 'master';
}

/// Whether [preview] repeats [name] so showing both would waste a line.
bool isDuplicateSessionPreview(String? name, String preview) {
  if (name == null) return false;
  final normalizedName = name
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .toLowerCase();
  if (normalizedName.isEmpty) return false;
  final normalizedPreview = preview
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .toLowerCase();
  if (normalizedPreview.isEmpty) return false;
  return normalizedName == normalizedPreview;
}

/// Compact provider-colored project badge shared by running and recent cards.
class SessionProjectBadge extends StatelessWidget {
  final String projectName;
  final Provider provider;
  final ProviderStyle providerStyle;
  final String? heroTag;

  const SessionProjectBadge({
    super.key,
    required this.projectName,
    required this.provider,
    required this.providerStyle,
    this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: providerStyle.background,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: providerStyle.border, width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ProviderIcon(provider, size: 11, color: providerStyle.foreground),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              projectName,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 11,
                height: 1.25,
                color: providerStyle.foreground,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
    if (heroTag == null) return badge;
    return Hero(
      tag: heroTag!,
      child: Material(color: Colors.transparent, child: badge),
    );
  }
}

/// Compact branch / worktree indicator.
///
/// Omits default branches (`main` / `master`) unless [isWorktree] is true, and
/// conveys worktree state via icon rather than a separate "worktree" label.
class SessionBranchChip extends StatelessWidget {
  final String branch;
  final bool isWorktree;
  final double maxWidth;

  const SessionBranchChip({
    super.key,
    required this.branch,
    this.isWorktree = false,
    this.maxWidth = 128,
  });

  static bool shouldShow(String branch, {bool isWorktree = false}) =>
      isWorktree || !isDefaultGitBranch(branch);

  @override
  Widget build(BuildContext context) {
    if (!shouldShow(branch, isWorktree: isWorktree)) {
      return const SizedBox.shrink();
    }
    final appColors = Theme.of(context).extension<AppColors>()!;
    final label = branch.trim();
    final tooltip = isWorktree
        ? (label.isEmpty ? 'Worktree' : 'Worktree: $label')
        : label;

    return Tooltip(
      message: tooltip,
      child: Semantics(
        label: tooltip,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isWorktree ? Icons.account_tree_outlined : Icons.fork_right,
                size: 12,
                color: appColors.subtleText,
              ),
              if (label.isNotEmpty) ...[
                const SizedBox(width: 2),
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(fontSize: 11, color: appColors.subtleText),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Count of work left running after the turn (agents, shells, monitors,
/// terminals). Kept small so it does not compete with the status label.
class SessionCountBadge extends StatelessWidget {
  final IconData icon;
  final int count;
  final String label;
  final Color color;

  const SessionCountBadge({
    super.key,
    required this.icon,
    required this.count,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 12, color: color),
              const SizedBox(width: 2),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Extends a header action's tap target to the header's edges while the
/// visible button keeps its size. The button still handles its own taps and
/// semantics; this region only catches the surrounding misses.
class SessionCardHeaderTapRegion extends StatelessWidget {
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final Widget child;

  const SessionCardHeaderTapRegion({
    super.key,
    required this.onTap,
    required this.padding,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: onTap,
      child: Padding(
        padding: padding,
        child: Center(child: child),
      ),
    );
  }
}

/// How many messages from other sessions wait for the session.
class SessionInboxBadge extends StatelessWidget {
  final int count;

  const SessionInboxBadge({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    return Container(
      key: const ValueKey('session_card_inbox_badge'),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: colorScheme.secondary.withValues(alpha: 0.32),
          width: 0.6,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.forum_outlined, size: 11, color: colorScheme.secondary),
          const SizedBox(width: 3),
          Text(
            l.sessionInboxBadge(count),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: colorScheme.onSecondaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class SessionQueuedInputBadge extends StatelessWidget {
  final QueuedInputItem item;

  const SessionQueuedInputBadge({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    final imageLabel = item.imageCount > 0
        ? ' · ${l.queuedInputImageCount(item.imageCount)}'
        : '';
    final semanticsLabel = '${l.queuedInputForNextTurn}$imageLabel';

    return Semantics(
      label: semanticsLabel,
      child: Tooltip(
        message: semanticsLabel,
        child: Container(
          key: const ValueKey('session_card_queue_badge'),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: colorScheme.primary.withValues(alpha: 0.32),
              width: 0.6,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.chat_bubble_outline,
                size: 11,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 3),
              Text(
                l.sessionCardQueuedInput,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onPrimaryContainer,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RunningSessionStopButton extends StatelessWidget {
  final VoidCallback onPressed;

  const RunningSessionStopButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    return IconButton(
      key: const ValueKey('running_session_stop_button'),
      onPressed: onPressed,
      tooltip: l.stopSession,
      icon: const Icon(Icons.stop_circle_outlined),
      iconSize: 17,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 28, height: 24),
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        foregroundColor: colorScheme.error,
        backgroundColor: colorScheme.errorContainer.withValues(alpha: 0.26),
      ),
    );
  }
}

String? formatSessionAgentLabel(String? nickname, String? role) {
  final trimmedNickname = nickname?.trim();
  final trimmedRole = role?.trim();
  final hasNickname = trimmedNickname != null && trimmedNickname.isNotEmpty;
  final hasRole = trimmedRole != null && trimmedRole.isNotEmpty;
  if (!hasNickname && !hasRole) return null;
  if (hasNickname && hasRole) return '$trimmedNickname [$trimmedRole]';
  return hasNickname ? trimmedNickname : '[$trimmedRole]';
}

class SessionAgentLabel extends StatelessWidget {
  final String label;

  const SessionAgentLabel({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      children: [
        Icon(Icons.smart_toy_outlined, size: 14, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            style: TextStyle(fontSize: 12, color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
