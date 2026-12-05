import '../../../widgets/shortcut_tooltip.dart';

import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/logo_style.dart';
import '../../../router/app_router.dart';
import '../../../services/app_update_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/sozoro_logo.dart';
import '../../../widgets/workspace_pane_chrome.dart';

/// Floating SliverAppBar for the session list screen.
///
/// Hides on scroll-down and snaps back on scroll-up (Material 3
/// enterAlways behaviour).
class SessionListSliverAppBar extends StatelessWidget {
  final VoidCallback onTitleTap;
  final VoidCallback onDisconnect;
  final VoidCallback? onOpenSettings;
  final bool forceElevated;
  final double? toolbarHeight;
  final String? bridgeLabel;

  /// Connection status under the Bridge name, such as "Connected over LAN".
  final String? statusLabel;

  /// Shows [statusLabel] as work in progress (while reconnecting).
  final bool reconnecting;
  final LogoStyle logoStyle;

  /// False when the actions live in the iPhone Duo control strip instead.
  final bool showActions;

  const SessionListSliverAppBar({
    super.key,
    required this.onTitleTap,
    required this.onDisconnect,
    this.onOpenSettings,
    this.forceElevated = false,
    this.toolbarHeight,
    this.bridgeLabel,
    this.statusLabel,
    this.reconnecting = false,
    this.logoStyle = LogoStyle.standard,
    this.showActions = true,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return SliverAppBar(
      floating: true,
      snap: true,
      forceElevated: forceElevated,
      toolbarHeight: toolbarHeight ?? kToolbarHeight,
      title: showActions
          ? GestureDetector(
              onTap: onTitleTap,
              child: _SessionListTitle(
                label: bridgeLabel,
                statusLabel: statusLabel,
                reconnecting: reconnecting,
                logoStyle: logoStyle,
              ),
            )
          : Row(
              children: [
                GestureDetector(
                  onTap: onTitleTap,
                  child: _SessionListTitle(logoStyle: logoStyle),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: SessionListBridgeMenuButton(
                    bridgeLabel: bridgeLabel,
                    onOpenSettings:
                        onOpenSettings ??
                        () => context.router.navigate(
                          SettingsRoute(
                            focusAppUpdate:
                                AppUpdateService.instance.cachedUpdate != null,
                          ),
                        ),
                    onDisconnect: onDisconnect,
                  ),
                ),
              ],
            ),
      actions: [
        if (showActions) ...[
          ShortcutTooltip(
            message: l.settings,
            shortcutId: 'open_settings',
            child: IconButton(
              key: const ValueKey('settings_button'),
              icon: Badge(
                isLabelVisible: AppUpdateService.instance.cachedUpdate != null,
                smallSize: 8,
                child: const Icon(Icons.settings),
              ),
              onPressed:
                  onOpenSettings ??
                  () => context.router.navigate(
                    SettingsRoute(
                      focusAppUpdate:
                          AppUpdateService.instance.cachedUpdate != null,
                    ),
                  ),
            ),
          ),
          IconButton(
            key: const ValueKey('disconnect_button'),
            icon: const Icon(Icons.link_off),
            onPressed: onDisconnect,
            tooltip: l.disconnect,
          ),
        ],
      ],
    );
  }
}

class SessionListPaneHeader extends StatelessWidget {
  final VoidCallback onTitleTap;
  final VoidCallback onOpenSettings;
  final VoidCallback? onDisconnect;
  final VoidCallback? onToggleSidebar;
  final String? bridgeLabel;

  /// Connection status under the Bridge name, such as "Connected over LAN".
  final String? statusLabel;

  /// Shows [statusLabel] as work in progress (while reconnecting).
  final bool reconnecting;
  final LogoStyle logoStyle;

  /// False while disconnected: the connect screen shows the logo itself.
  final bool showLogo;

  /// False when the actions live in the iPhone Duo control strip instead.
  final bool showActions;

  const SessionListPaneHeader({
    super.key,
    required this.onTitleTap,
    required this.onOpenSettings,
    this.onDisconnect,
    this.onToggleSidebar,
    this.bridgeLabel,
    this.statusLabel,
    this.reconnecting = false,
    this.logoStyle = LogoStyle.standard,
    this.showLogo = true,
    this.showActions = true,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final disconnect = onDisconnect;
    final toggleSidebar = onToggleSidebar;
    final chrome = resolveWorkspacePaneChrome(
      platform: Theme.of(context).platform,
      isAdaptiveWorkspace: true,
      isLeftPaneVisible: true,
      slot: WorkspacePaneSlot.left,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 300;
        final tightMacOS =
            chrome.useMacOSAdaptiveChrome && constraints.maxWidth < 252;
        final headerPadding = tightMacOS
            ? EdgeInsets.fromLTRB(
                chrome.leadingInset + 4,
                kWorkspacePaneVerticalPadding,
                4,
                kWorkspacePaneVerticalPadding,
              )
            : chrome.headerPadding(
                trailing: chrome.useMacOSAdaptiveChrome || !narrow ? 8 : 0,
              );

        return SizedBox(
          height: chrome.toolbarHeight,
          child: Padding(
            padding: headerPadding,
            child: Row(
              children: [
                if (toggleSidebar != null && chrome.useMacOSAdaptiveChrome)
                  _PaneHeaderActionButton(
                    key: const ValueKey('sidebar_toggle_button'),
                    tooltip: l.menuToggleSidebar,
                    shortcutId: 'toggle_sidebar',
                    onPressed: toggleSidebar,
                    icon: const Icon(Icons.view_sidebar_outlined),
                    compact: true,
                    tight: tightMacOS,
                  ),
                if (!showActions) ...[
                  if (showLogo) ...[
                    GestureDetector(
                      onTap: onTitleTap,
                      child: _SessionListTitle(
                        key: const ValueKey('session_list_pane_title'),
                        logoStyle: logoStyle,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: SessionListBridgeMenuButton(
                      bridgeLabel: bridgeLabel,
                      onOpenSettings: onOpenSettings,
                      onDisconnect: onDisconnect,
                    ),
                  ),
                ] else if (!showLogo && !chrome.useMacOSAdaptiveChrome)
                  const Spacer()
                else if (!chrome.useMacOSAdaptiveChrome)
                  Expanded(
                    child: GestureDetector(
                      onTap: onTitleTap,
                      child: _SessionListTitle(
                        key: const ValueKey('session_list_pane_title'),
                        label: bridgeLabel,
                        statusLabel: statusLabel,
                        reconnecting: reconnecting,
                        logoStyle: logoStyle,
                      ),
                    ),
                  )
                else
                  const Expanded(
                    child: MacOSWindowDragHandle(child: SizedBox.expand()),
                  ),
                if (showActions) ...[
                  if (toggleSidebar != null && !chrome.useMacOSAdaptiveChrome)
                    _PaneHeaderActionButton(
                      key: const ValueKey('sidebar_toggle_button'),
                      tooltip: l.menuToggleSidebar,
                      shortcutId: 'toggle_sidebar',
                      onPressed: toggleSidebar,
                      icon: const Icon(Icons.view_sidebar_outlined),
                      compact: false,
                    ),
                  _PaneHeaderActionButton(
                    key: const ValueKey('settings_button'),
                    tooltip: l.settings,
                    shortcutId: 'open_settings',
                    onPressed: onOpenSettings,
                    icon: Badge(
                      isLabelVisible:
                          AppUpdateService.instance.cachedUpdate != null,
                      smallSize: 8,
                      child: const Icon(Icons.settings),
                    ),
                    compact: chrome.useMacOSAdaptiveChrome,
                    tight: tightMacOS,
                  ),
                  if (disconnect != null)
                    _PaneHeaderActionButton(
                      key: const ValueKey('disconnect_button'),
                      tooltip: l.disconnect,
                      onPressed: disconnect,
                      icon: const Icon(Icons.link_off),
                      compact: chrome.useMacOSAdaptiveChrome,
                      tight: tightMacOS,
                    ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The logo, followed by the Bridge name and the connection status when
/// there is one to show.
class _SessionListTitle extends StatelessWidget {
  final String? label;
  final String? statusLabel;
  final bool reconnecting;
  final LogoStyle logoStyle;

  const _SessionListTitle({
    super.key,
    this.label,
    this.statusLabel,
    this.reconnecting = false,
    required this.logoStyle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = this.label;
    final statusLabel = this.statusLabel;
    final hasLabel = label != null && label.isNotEmpty;
    final hasStatus = statusLabel != null && statusLabel.isNotEmpty;
    final logo = SozoroLogo(style: logoStyle);
    if (!hasLabel && !hasStatus) return logo;

    final statusColor = reconnecting
        ? theme.extension<AppColors>()?.statusApproval ??
              theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        logo,
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasLabel)
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
              if (hasStatus)
                Row(
                  key: const ValueKey('session_list_connection_status'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (reconnecting) ...[
                      SizedBox(
                        width: 10,
                        height: 10,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.5,
                          color: statusColor,
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        statusLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 12,
                          height: 1.3,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PaneHeaderActionButton extends StatelessWidget {
  final String tooltip;

  /// Entry of the shortcut catalog whose keys follow the tooltip.
  final String? shortcutId;
  final VoidCallback onPressed;
  final Widget icon;
  final bool compact;
  final bool tight;

  const _PaneHeaderActionButton({
    super.key,
    required this.tooltip,
    this.shortcutId,
    required this.onPressed,
    required this.icon,
    this.compact = false,
    this.tight = false,
  });

  @override
  Widget build(BuildContext context) {
    final extent = tight ? 28.0 : 32.0;
    return ShortcutTooltip(
      message: tooltip,
      shortcutId: shortcutId,
      child: IconButton(
        // Match the chat AppBar actions in the adjacent pane.
        iconSize: compact ? 18 : null,
        color: compact ? Theme.of(context).colorScheme.onSurfaceVariant : null,
        style: compact
            ? IconButton.styleFrom(
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                minimumSize: Size.square(extent),
                maximumSize: Size.square(extent),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              )
            : null,
        padding: compact ? EdgeInsets.zero : null,
        constraints: compact
            ? BoxConstraints.tightFor(width: extent, height: extent)
            : null,
        visualDensity: compact ? null : VisualDensity.compact,
        onPressed: onPressed,
        icon: icon,
      ),
    );
  }
}

/// The bridge label of the title row, opening the actions that left the app
/// bar for the iPhone Duo control strip: settings and disconnect.
class SessionListBridgeMenuButton extends StatelessWidget {
  const SessionListBridgeMenuButton({
    super.key,
    required this.bridgeLabel,
    required this.onOpenSettings,
    required this.onDisconnect,
  });

  final String? bridgeLabel;
  final VoidCallback onOpenSettings;
  final VoidCallback? onDisconnect;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final hasUpdate = AppUpdateService.instance.cachedUpdate != null;
    final label = bridgeLabel;

    return PopupMenuButton<VoidCallback>(
      key: const ValueKey('session_list_bridge_menu'),
      tooltip: l.settings,
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        PopupMenuItem(
          key: const ValueKey('settings_button'),
          value: onOpenSettings,
          child: ListTile(
            leading: Badge(
              isLabelVisible: hasUpdate,
              smallSize: 8,
              child: const Icon(Icons.settings),
            ),
            title: Text(l.settings),
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ),
        if (onDisconnect case final disconnect?) ...[
          const PopupMenuDivider(),
          PopupMenuItem(
            key: const ValueKey('disconnect_button'),
            value: disconnect,
            child: ListTile(
              leading: Icon(Icons.link_off, color: cs.error),
              title: Text(l.disconnect, style: TextStyle(color: cs.error)),
              dense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
      ],
      child: Container(
        padding: const EdgeInsets.only(left: 10, right: 4, top: 4, bottom: 4),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (label != null && label.isNotEmpty)
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
            Badge(
              isLabelVisible: hasUpdate,
              smallSize: 8,
              child: Icon(
                Icons.expand_more,
                size: 20,
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
