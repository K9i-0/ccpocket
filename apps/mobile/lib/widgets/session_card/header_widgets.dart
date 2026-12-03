import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../models/messages.dart';
import '../../theme/app_theme.dart';
import '../../theme/provider_style.dart';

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
    final label = l.sessionInboxBadge(count);
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: Padding(
          key: const ValueKey('session_card_inbox_badge'),
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.forum_outlined,
                size: 13,
                color: colorScheme.secondary,
              ),
              const SizedBox(width: 2),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.secondary,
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
        child: Padding(
          key: const ValueKey('session_card_queue_badge'),
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Icon(
            Icons.schedule_send_outlined,
            size: 14,
            color: colorScheme.primary,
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

/// Muted placeholder title shown when a session has no assigned name.
/// When [onTap] is provided, tapping the label opens the rename dialog.
class UnnamedSessionTitle extends StatelessWidget {
  final Key? buttonKey;
  final VoidCallback? onTap;

  const UnnamedSessionTitle({super.key, this.buttonKey, this.onTap});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final subtleColor =
        theme.extension<AppColors>()?.subtleText ??
        theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.65);
    final label = Text(
      l.unnamedSession,
      style: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        height: 1.25,
        color: subtleColor,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    if (onTap == null) return label;
    return Tooltip(
      message: l.rename,
      child: Semantics(
        button: true,
        label: '${l.unnamedSession} (${l.rename})',
        excludeSemantics: true,
        child: InkWell(
          key: buttonKey,
          onTap: onTap,
          borderRadius: BorderRadius.circular(4),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 1),
            child: label,
          ),
        ),
      ),
    );
  }
}
