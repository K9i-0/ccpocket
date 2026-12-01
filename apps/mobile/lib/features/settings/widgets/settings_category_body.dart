import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/machine.dart';
import '../../../services/bridge_service.dart';
import '../../../widgets/workspace_pane_chrome.dart';
import '../../gallery/gallery_screen.dart';
import '../../local_bridge/local_bridge_screen.dart';
import '../../local_bridge/state/local_bridge_cubit.dart';
import '../../session_list/workspace_shell_screen.dart';
import '../models/settings_catalog.dart';
import '../sections/about_settings_section.dart';
import '../sections/agents_settings_section.dart';
import '../sections/appearance_settings_section.dart';
import '../sections/connection_settings_section.dart';
import '../sections/git_settings_section.dart';
import '../sections/input_settings_section.dart';
import '../sections/notification_settings_section.dart';
import '../sections/shortcuts_settings_section.dart';
import '../sections/support_settings_section.dart';
import 'settings_category_visuals.dart';
import 'settings_home.dart';
import 'settings_tiles.dart';
import 'settings_visibility_builder.dart';
import 'usage_section.dart';

/// Scrollable content of one settings category.
class SettingsCategoryBody extends StatelessWidget {
  const SettingsCategoryBody({
    super.key,
    required this.category,
    required this.environment,
    required this.onUpdateBridge,
    this.onOpenCategory,
    this.createLocalBridgeCubit,
    this.highlight,
    this.showHeader = false,
    this.allowInlineCategories = false,
  });

  final SettingsCategory category;
  final ValueListenable<SettingsEnvironment> environment;
  final ValueChanged<MachineWithStatus> onUpdateBridge;
  final SettingsOpenCategory? onOpenCategory;
  final LocalBridgeCubit Function()? createLocalBridgeCubit;
  final SettingsHighlightRequest? highlight;

  /// Shows a large title, used in the two-pane layout.
  final bool showHeader;

  /// Allows rendering inline categories (such as Usage) in the detail pane.
  final bool allowInlineCategories;

  void _closeSettings(BuildContext context) {
    final shell = WorkspaceShellScreen.maybeOf(context);
    if (shell != null) {
      shell.popCenterOverlay();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  /// The Connection page with "Bridge on this Mac" as one of its sections.
  /// The cubit lives here so the section and the save bar below the scroll
  /// view share it, and it survives the Bridge restarting.
  Widget _connectionWithLocalBridge(BuildContext context, Widget scrollView) {
    return BlocProvider<LocalBridgeCubit>(
      create: (context) =>
          (createLocalBridgeCubit?.call() ??
                // Manage the Bridge the app is pointed at, not another one
                // that happens to listen on the default port.
                LocalBridgeCubit(
                  port: loopbackBridgePort(
                    context.read<BridgeService>().lastUrl,
                  ),
                ))
            ..load(),
      child: Column(
        key: const ValueKey('settings_connection_with_local_bridge'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: scrollView),
          const LocalBridgeUnsavedBarSlot(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return SettingsAccent(
      color: category.color(brightness),
      child: SettingsHighlightScope(
        request: highlight,
        child: SettingsVisibilityBuilder(
          environment: environment,
          builder: (context, state, visibility, env) {
            // "Bridge on this Mac" stopped being a page of its own while it
            // was open (the app now points at this Mac's Bridge): the same
            // controls are on the Connection page.
            final category =
                this.category == SettingsCategory.localBridge &&
                    visibility.localBridgeMerged
                ? SettingsCategory.connection
                : this.category;
            if (!visibleSettingsCategories(
              visibility,
              includeInline: allowInlineCategories,
            ).contains(category)) {
              // e.g. the Bridge disconnected while this page was open.
              return const _CategoryUnavailable();
            }
            if (category == SettingsCategory.gallery) {
              return Column(
                key: const ValueKey('settings_category_gallery'),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (showHeader) _CategoryHeader(category: category),
                  const Expanded(
                    child: SettingsItem(
                      id: SettingsEntryIds.gallery,
                      framed: true,
                      child: GalleryScreen(embedded: true, showAppBar: false),
                    ),
                  ),
                ],
              );
            }
            if (category == SettingsCategory.localBridge) {
              return Column(
                key: const ValueKey('settings_category_localBridge'),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (showHeader) _CategoryHeader(category: category),
                  Expanded(
                    child: SettingsItem(
                      id: SettingsEntryIds.localBridgeManage,
                      framed: true,
                      child: LocalBridgeScreen(
                        embedded: true,
                        showAppBar: false,
                        createCubit: createLocalBridgeCubit,
                        onClose: () => _closeSettings(context),
                      ),
                    ),
                  ),
                ],
              );
            }
            final section = switch (category) {
              SettingsCategory.connection => ConnectionSettingsSection(
                state: state,
                visibility: visibility,
                onUpdateBridge: onUpdateBridge,
                onOpenLocalBridge: onOpenCategory == null
                    ? null
                    : () => onOpenCategory!(SettingsCategory.localBridge),
                onCloseSettings: () => _closeSettings(context),
              ),
              SettingsCategory.localBridge => const SizedBox.shrink(),
              SettingsCategory.gallery => const SizedBox.shrink(),
              SettingsCategory.notifications => NotificationSettingsSection(
                state: state,
                visibility: visibility,
              ),
              SettingsCategory.usage => Padding(
                padding: const EdgeInsets.only(top: 4),
                child: SettingsItem(
                  id: SettingsEntryIds.usage,
                  framed: true,
                  child: UsageSection(
                    bridgeService: context.read<BridgeService>(),
                    showTitle: false,
                  ),
                ),
              ),
              SettingsCategory.appearance => AppearanceSettingsSection(
                state: state,
                visibility: visibility,
                environment: env,
              ),
              SettingsCategory.input => InputSettingsSection(
                state: state,
                visibility: visibility,
              ),
              SettingsCategory.agents => AgentsSettingsSection(
                state: state,
                visibility: visibility,
              ),
              SettingsCategory.git => GitSettingsSection(state: state),
              SettingsCategory.shortcuts => const ShortcutsSettingsSection(),
              SettingsCategory.support => SupportSettingsSection(
                visibility: visibility,
              ),
              SettingsCategory.about => AboutSettingsSection(
                visibility: visibility,
              ),
            };
            final scrollView = SingleChildScrollView(
              key: PageStorageKey('settings_category_${category.name}'),
              padding: EdgeInsets.only(
                bottom: 32 + MediaQuery.paddingOf(context).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (showHeader) _CategoryHeader(category: category),
                  section,
                ],
              ),
            );
            return category == SettingsCategory.connection &&
                    visibility.localBridgeMerged
                ? _connectionWithLocalBridge(context, scrollView)
                : scrollView;
          },
        ),
      ),
    );
  }
}

class _CategoryUnavailable extends StatelessWidget {
  const _CategoryUnavailable();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Center(
      key: const ValueKey('settings_category_unavailable'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.link_off_rounded,
            size: 40,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text(
            l.settingsStatusDisconnectedTitle,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryHeader extends StatelessWidget {
  const _CategoryHeader({required this.category});

  final SettingsCategory category;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          SettingsCategoryBadge(
            icon: category.icon,
            color: category.color(theme.brightness),
            size: 40,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              category.title(l),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Full-screen page for one category (single-pane layout).
class SettingsCategoryPage extends StatelessWidget {
  const SettingsCategoryPage({
    super.key,
    required this.category,
    required this.environment,
    required this.onUpdateBridge,
    this.onOpenCategory,
    this.createLocalBridgeCubit,
    this.highlight,
  });

  final SettingsCategory category;
  final ValueListenable<SettingsEnvironment> environment;
  final ValueChanged<MachineWithStatus> onUpdateBridge;
  final SettingsOpenCategory? onOpenCategory;
  final LocalBridgeCubit Function()? createLocalBridgeCubit;
  final SettingsHighlightRequest? highlight;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final shell = WorkspaceShellScreen.maybeOf(context);
    final chrome = resolveWorkspacePaneChrome(
      platform: Theme.of(context).platform,
      isAdaptiveWorkspace: shell != null && !shell.isSinglePane,
      isLeftPaneVisible: shell?.isLeftPaneVisible ?? false,
      slot: WorkspacePaneSlot.center,
    );
    final leading = IconButton(
      onPressed: () => Navigator.of(context).maybePop(),
      style: chrome.useMacOSAdaptiveChrome ? chrome.compactButtonStyle() : null,
      icon: const BackButtonIcon(),
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    );
    return Scaffold(
      key: ValueKey('settings_category_page_${category.name}'),
      appBar: chrome.wrapAppBar(
        AppBar(
          toolbarHeight: chrome.toolbarHeight,
          title: chrome.wrapTitle(Text(category.title(l))),
          automaticallyImplyLeading: false,
          leading: chrome.wrapLeading(leading),
          leadingWidth: chrome.resolveLeadingWidth(
            hasLeading: true,
            baseWidth: chrome.useMacOSAdaptiveChrome
                ? kWorkspaceMacOSToolbarLeadingSlotWidth
                : kToolbarHeight,
          ),
          titleSpacing: chrome.resolveTitleSpacing(hasLeading: true),
        ),
      ),
      body: SettingsCategoryBody(
        category: category,
        environment: environment,
        onUpdateBridge: onUpdateBridge,
        onOpenCategory: onOpenCategory,
        createLocalBridgeCubit: createLocalBridgeCubit,
        highlight: highlight,
      ),
    );
  }
}
