import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/machine_manager_cubit.dart';
import '../../services/connect_deep_link_scope.dart';
import '../../services/connection_url_parser.dart';
import '../../widgets/workspace_pane_chrome.dart';
import '../session_list/workspace_shell_screen.dart';
import '../settings/widgets/bridge_update_status_tile.dart';
import '../settings/widgets/settings_tiles.dart';
import 'data/local_bridge_client.dart';
import 'data/local_bridge_launcher.dart';
import 'state/local_bridge_cubit.dart';
import 'state/local_bridge_state.dart';
import 'widgets/local_bridge_first_run_ready_card.dart';
import 'widgets/local_bridge_logs_screen.dart';
import 'widgets/local_bridge_pairing_card.dart';
import 'widgets/local_bridge_permissions_card.dart';
import 'widgets/local_bridge_setting_editors.dart';
import 'widgets/local_bridge_settings_section.dart';
import 'widgets/local_bridge_status_card.dart';
import 'widgets/local_bridge_tools_card.dart';
import 'widgets/local_bridge_unavailable_view.dart';
import '../../widgets/app_toast.dart';

/// Opens [LocalBridgeScreen] on top of the current route.
Future<void> openLocalBridgeScreen(
  BuildContext context, {
  bool? firstRunFlow,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => LocalBridgeScreen(firstRunFlow: firstRunFlow),
  ),
);

/// Opens [LocalBridgeScreen] from the session list pane: beside the list in
/// the multi-pane workspace, as a route otherwise.
void openLocalBridgeFromList(BuildContext context, {bool? firstRunFlow}) {
  final shell = WorkspaceShellScreen.maybeOf(context);
  if (shell != null && !shell.isSinglePane) {
    shell.openLocalBridgeCenter();
  } else {
    openLocalBridgeScreen(context, firstRunFlow: firstRunFlow);
  }
}

/// Manages the Bridge running on this machine: status, pairing QR, required
/// tools, settings and logs. See docs/design/local-bridge-management.md.
class LocalBridgeScreen extends StatelessWidget {
  const LocalBridgeScreen({
    super.key,
    this.createCubit,
    this.embedded = false,
    this.showAppBar = true,
    this.onClose,
    this.firstRunFlow,
    this.launchExternalUrl,
  });

  /// Shown in the workspace's center pane rather than as a route.
  final bool embedded;

  /// When false, renders without an outer Scaffold/AppBar so it can be embedded
  /// directly inside the Settings detail pane.
  final bool showAppBar;

  /// Closes the screen; defaults to popping the route.
  final VoidCallback? onClose;

  /// Overrides first-run UX (prominent ready card + expanded pairing QR).
  /// When null, auto-detects first-run when [MachineManagerCubit] is present
  /// and has no saved machines yet.
  final bool? firstRunFlow;

  /// Overrides the cubit (tests).
  final LocalBridgeCubit Function()? createCubit;

  /// Overrides launching external URLs such as the Node.js installer page
  /// (tests).
  final ExternalUrlLauncher? launchExternalUrl;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => (createCubit?.call() ?? LocalBridgeCubit())..load(),
      child: LocalBridgeView(
        embedded: embedded,
        showAppBar: showAppBar,
        onClose: onClose,
        firstRunFlow: firstRunFlow,
        launchExternalUrl: launchExternalUrl,
      ),
    );
  }
}

class LocalBridgeView extends StatefulWidget {
  const LocalBridgeView({
    super.key,
    this.embedded = false,
    this.showAppBar = true,
    this.inline = false,
    this.portLocked = false,
    this.connectedHere = false,
    this.refreshMachineId,
    this.onClose,
    this.firstRunFlow,
    this.launchExternalUrl,
  });

  final bool embedded;
  final bool showAppBar;

  /// Renders as a section of a page that scrolls and shows
  /// [LocalBridgeUnsavedBar] itself (Settings > Connection on a Mac that is
  /// not pointed at another machine's Bridge).
  final bool inline;

  /// The port follows the connection, so it cannot be changed here.
  final bool portLocked;

  /// This app is connected to the Bridge being managed: the page around
  /// already shows the connection and its tools.
  final bool connectedHere;

  /// Machine ID to re-check health/version after a restart completes.
  final String? refreshMachineId;
  final VoidCallback? onClose;
  final bool? firstRunFlow;
  final ExternalUrlLauncher? launchExternalUrl;

  @override
  State<LocalBridgeView> createState() => _LocalBridgeViewState();
}

class _LocalBridgeViewState extends State<LocalBridgeView> {
  bool _startedInSession = false;

  Future<void> _changePort(BuildContext context) async {
    final cubit = context.read<LocalBridgeCubit>();
    final l = AppLocalizations.of(context);
    final result = await showDialog<SettingEdit>(
      context: context,
      builder: (_) => TextSettingDialog(
        title: l.localBridgeChangePort,
        initialValue: '${cubit.state.port}',
        numeric: true,
        canReset: false,
      ),
    );
    final port = result?.value;
    if (port is int && port > 0 && port <= 65535) await cubit.setPort(port);
  }

  void _showFailure(BuildContext context, LocalBridgeFailure failure) {
    final l = AppLocalizations.of(context);
    final message = switch (failure) {
      LocalBridgeFailure.notSupervised => l.localBridgeNotSupervised,
      LocalBridgeFailure.invalidSettings => l.localBridgeInvalidSettings,
      LocalBridgeFailure.notRunning => l.localBridgeRestartFailed,
      _ => l.localBridgeActionFailed,
    };
    AppToast.of(context)
      ..hide()
      ..show(message);
    context.read<LocalBridgeCubit>().clearActionFailure();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final shell = WorkspaceShellScreen.maybeOf(context);
    final machineCubit = context.watch<MachineManagerCubit?>();
    final isFirstRun =
        widget.firstRunFlow ?? (machineCubit?.state.machines.isEmpty ?? false);
    final chrome = resolveWorkspacePaneChrome(
      platform: Theme.of(context).platform,
      isAdaptiveWorkspace: shell != null && !shell.isSinglePane,
      isLeftPaneVisible: shell?.isLeftPaneVisible ?? false,
      slot: WorkspacePaneSlot.center,
    );
    void close() => widget.onClose != null
        ? widget.onClose!()
        : Navigator.of(context).maybePop();
    final leading = widget.embedded
        ? IconButton(
            key: const ValueKey('embedded_local_bridge_back_button'),
            onPressed: close,
            style: chrome.useMacOSAdaptiveChrome
                ? chrome.compactButtonStyle()
                : null,
            icon: const Icon(Icons.arrow_back),
            tooltip: l.back,
          )
        : null;
    return BlocConsumer<LocalBridgeCubit, LocalBridgeState>(
      listenWhen: (previous, current) =>
          current.actionFailure != null &&
          previous.actionFailure != current.actionFailure,
      listener: (context, state) => _showFailure(context, state.actionFailure!),
      builder: (context, state) {
        final cubit = context.read<LocalBridgeCubit>();
        Widget unavailable({
          bool scrollable = true,
        }) => LocalBridgeUnavailableView(
          scrollable: scrollable,
          phase: state.phase,
          port: state.port,
          detail: state.errorDetail,
          onRetry: cubit.load,
          onStart: state.canStart
              ? () async {
                  // First start from the app: expand pairing QR right away
                  // and prompt for the essential macOS permissions if needed.
                  if (await cubit.start() && mounted) {
                    setState(() => _startedInSession = true);
                    if (cubit.state.permissionsNeedAttention) {
                      await showLocalBridgePermissionsDialog(this.context);
                    }
                  }
                }
              : null,
          onOpenLoginItems: () =>
              cubit.openPermissionSettings(BridgePermission.loginItem),
          onUnregister: cubit.stop,
          busy: state.busy,
          registration: state.launcherRegistration,
          problem: state.launcherProblem,
          problemNodeVersion: state.launcherStatus?.nodeVersion,
          startFailed: state.startFailed,
          launchExternalUrl: widget.launchExternalUrl,
        );
        final body = switch (state.phase) {
          LocalBridgePhase.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          LocalBridgePhase.ready => LocalBridgeReadyBody(
            state: state,
            onClose: close,
            firstRunFlow: isFirstRun,
            initiallyShowQr: isFirstRun || _startedInSession,
          ),
          _ => unavailable(),
        };
        final unsavedBar = state.hasEdits
            ? LocalBridgeUnsavedBar(
                saving: state.busy == LocalBridgeBusy.saving,
                onSave: () => saveLocalBridgeSettings(context),
                onDiscard: cubit.discardEdits,
              )
            : null;
        if (widget.inline) {
          return Column(
            key: const ValueKey('local_bridge_merged_view'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 8, right: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: SettingsSectionHeader(title: l.localBridgeTitle),
                    ),
                    IconButton(
                      key: const ValueKey('local_bridge_refresh_button'),
                      tooltip: l.refresh,
                      visualDensity: VisualDensity.compact,
                      onPressed: state.busy == LocalBridgeBusy.none
                          ? () => cubit.load(showLoading: false)
                          : null,
                      icon: const Icon(Icons.refresh_rounded, size: 20),
                    ),
                    if (!widget.portLocked)
                      PopupMenuButton<void>(
                        key: const ValueKey('local_bridge_menu_button'),
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            key: const ValueKey(
                              'local_bridge_change_port_item',
                            ),
                            onTap: () => _changePort(context),
                            child: Text(l.localBridgeChangePort),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              switch (state.phase) {
                LocalBridgePhase.loading => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(child: CircularProgressIndicator()),
                ),
                LocalBridgePhase.ready => LocalBridgeReadyContent(
                  state: state,
                  onClose: close,
                  firstRunFlow: isFirstRun && !widget.connectedHere,
                  initiallyShowQr:
                      (isFirstRun && !widget.connectedHere) ||
                      _startedInSession,
                  connectedHere: widget.connectedHere,
                  refreshMachineId: widget.refreshMachineId,
                ),
                _ => unavailable(scrollable: false),
              },
            ],
          );
        }
        if (!widget.showAppBar) {
          return Column(
            key: const ValueKey('local_bridge_inline_view'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      key: const ValueKey('local_bridge_refresh_button'),
                      tooltip: l.refresh,
                      onPressed: state.busy == LocalBridgeBusy.none
                          ? () => cubit.load(showLoading: false)
                          : null,
                      icon: const Icon(Icons.refresh_rounded),
                    ),
                    PopupMenuButton<void>(
                      key: const ValueKey('local_bridge_menu_button'),
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          key: const ValueKey('local_bridge_change_port_item'),
                          onTap: () => _changePort(context),
                          child: Text(l.localBridgeChangePort),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(child: body),
              ?unsavedBar,
            ],
          );
        }
        return Scaffold(
          appBar: AppBar(
            // In the center pane the chrome leaves room for the macOS window
            // controls; a pushed route keeps the default back button.
            toolbarHeight: widget.embedded ? chrome.toolbarHeight : null,
            automaticallyImplyLeading: !widget.embedded,
            leading: widget.embedded ? chrome.wrapLeading(leading) : null,
            leadingWidth: widget.embedded
                ? chrome.resolveLeadingWidth(
                    hasLeading: true,
                    baseWidth: chrome.useMacOSAdaptiveChrome
                        ? kWorkspaceMacOSToolbarLeadingSlotWidth
                        : kToolbarHeight,
                  )
                : null,
            titleSpacing: widget.embedded
                ? chrome.resolveTitleSpacing(hasLeading: true)
                : null,
            title: widget.embedded
                ? chrome.wrapTitle(Text(l.localBridgeTitle))
                : Text(l.localBridgeTitle),
            actions: [
              IconButton(
                key: const ValueKey('local_bridge_refresh_button'),
                tooltip: l.refresh,
                onPressed: state.busy == LocalBridgeBusy.none
                    ? () => cubit.load(showLoading: false)
                    : null,
                icon: const Icon(Icons.refresh_rounded),
              ),
              PopupMenuButton<void>(
                key: const ValueKey('local_bridge_menu_button'),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    key: const ValueKey('local_bridge_change_port_item'),
                    onTap: () => _changePort(context),
                    child: Text(l.localBridgeChangePort),
                  ),
                ],
              ),
            ],
          ),
          body: body,
          bottomNavigationBar: unsavedBar,
        );
      },
    );
  }
}

/// [LocalBridgeReadyContent] as a page of its own.
class LocalBridgeReadyBody extends StatelessWidget {
  const LocalBridgeReadyBody({
    super.key,
    required this.state,
    required this.onClose,
    this.firstRunFlow = false,
    this.initiallyShowQr = false,
  });

  final VoidCallback onClose;
  final LocalBridgeState state;
  final bool firstRunFlow;
  final bool initiallyShowQr;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          key: const ValueKey('local_bridge_list'),
          padding: const EdgeInsets.only(top: 12, bottom: 32),
          children: [
            LocalBridgeReadyContent(
              state: state,
              onClose: onClose,
              firstRunFlow: firstRunFlow,
              initiallyShowQr: initiallyShowQr,
            ),
          ],
        ),
      ),
    );
  }
}

/// Confirms and restarts the local Bridge.
///
/// When [updateTargetVersion] is provided, the dialog explains that restarting
/// updates the Bridge to that version.
Future<bool> confirmLocalBridgeRestart(
  BuildContext context, {
  String? currentVersion,
  String? updateTargetVersion,
  String? refreshMachineId,
}) async {
  final l = AppLocalizations.of(context);
  final cubit = context.read<LocalBridgeCubit>();
  final machineCubit = context.read<MachineManagerCubit?>();
  final sessions = cubit.state.status?.sessions ?? 0;
  final isUpdate = updateTargetVersion != null;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(
        isUpdate
            ? l.localBridgeRestartToUpdateConfirmTitle
            : l.localBridgeRestartConfirmTitle,
      ),
      content: Text(
        [
          if (isUpdate && currentVersion != null)
            l.localBridgeRestartToUpdateConfirmVersion(
              currentVersion,
              updateTargetVersion,
            ),
          if (sessions > 0) l.localBridgeRestartConfirmSessions(sessions),
          l.localBridgeRestartConfirmBody,
        ].join('\n'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l.cancel),
        ),
        FilledButton(
          key: const ValueKey('local_bridge_restart_confirm_button'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(isUpdate ? l.localBridgeRestartToUpdate : l.restart),
        ),
      ],
    ),
  );
  if (confirmed != true) return false;
  final restarted = await cubit.restart();
  if (restarted && refreshMachineId != null && machineCubit != null) {
    unawaited(machineCubit.checkHealth(refreshMachineId));
  }
  return restarted;
}

/// Status, pairing, tools, permissions, settings and logs of a running
/// Bridge, without a scroll view of its own.
class LocalBridgeReadyContent extends StatelessWidget {
  const LocalBridgeReadyContent({
    super.key,
    required this.state,
    required this.onClose,
    this.firstRunFlow = false,
    this.initiallyShowQr = false,
    this.connectedHere = false,
    this.refreshMachineId,
  });

  final VoidCallback onClose;
  final LocalBridgeState state;
  final bool firstRunFlow;
  final bool initiallyShowQr;

  /// This app is connected to this Bridge: nothing to connect.
  final bool connectedHere;

  /// Machine ID to re-check health/version after a restart completes.
  final String? refreshMachineId;

  /// Reuse the host of a machine already saved for this Bridge
  /// (`localhost` or `127.0.0.1`) so connecting does not add a duplicate.
  String _loopbackHost(BuildContext context, int port) {
    final machines =
        context.read<MachineManagerCubit?>()?.state.machines ?? const [];
    for (final entry in machines) {
      final machine = entry.machine;
      if (machine.port == port &&
          const {'localhost', '127.0.0.1'}.contains(machine.host)) {
        return machine.host;
      }
    }
    return '127.0.0.1';
  }

  Future<void> _confirmStop(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final cubit = context.read<LocalBridgeCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.localBridgeStopConfirmTitle),
        content: Text(l.localBridgeStopConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.cancel),
          ),
          FilledButton(
            key: const ValueKey('local_bridge_stop_confirm_button'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.localBridgeStop),
          ),
        ],
      ),
    );
    if (confirmed == true) await cubit.stop();
  }

  Future<void> _confirmRotateKey(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final cubit = context.read<LocalBridgeCubit>();
    final messenger = AppToast.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.localBridgeRotateKey),
        content: Text(l.localBridgeRotateKeyConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.cancel),
          ),
          FilledButton(
            key: const ValueKey('local_bridge_rotate_key_confirm_button'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.localBridgeRotateKey),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (await cubit.rotateApiKey()) {
      messenger.show(l.localBridgeRotateKeyDone);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cubit = context.read<LocalBridgeCubit>();
    final latestBridgeVersion = context
        .watch<MachineManagerCubit?>()
        ?.state
        .latestBridgeVersion;
    final status = state.status;
    final pairing = state.pairing;
    if (status == null) return const SizedBox.shrink();
    final updateTargetVersion =
        BridgeUpdateStatus.resolveUpdateTargetForVersion(
          status.version,
          latestBridgeVersion: latestBridgeVersion,
        );
    // Handled by the session list exactly like a scanned pairing QR code.
    final connectLinks = ConnectDeepLinkScope.maybeOf(context);
    final VoidCallback? onConnectHere =
        connectedHere || connectLinks == null || pairing == null
        ? null
        : () {
            connectLinks.value = ConnectionParams(
              serverUrl:
                  'ws://${_loopbackHost(context, status.port)}:${status.port}',
              token: pairing.token,
            );
            // The session list takes over from here.
            onClose();
          };
    final pairingSection = pairing == null
        ? const <Widget>[]
        : <Widget>[
            SettingsSectionHeader(title: l.localBridgePairingTitle),
            LocalBridgePairingCard(
              pairing: pairing,
              canRotateApiKey: status.canRotateApiKey,
              initiallyShowQr: initiallyShowQr,
              onRotateApiKey: state.busy == LocalBridgeBusy.none
                  ? () => _confirmRotateKey(context)
                  : null,
            ),
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (firstRunFlow) ...[
          LocalBridgeFirstRunReadyCard(
            busy: state.busy,
            onConnectHere: onConnectHere,
          ),
          ...pairingSection,
          const SizedBox(height: 16),
        ],
        LocalBridgeStatusCard(
          status: status,
          restartRequired: state.restartRequired,
          busy: state.busy,
          updateTargetVersion: updateTargetVersion,
          onRestart: () => confirmLocalBridgeRestart(
            context,
            currentVersion: status.version,
            updateTargetVersion: updateTargetVersion,
            refreshMachineId: refreshMachineId,
          ),
          onStop: state.managedByApp ? () => _confirmStop(context) : null,
          onConnectHere: firstRunFlow ? null : onConnectHere,
        ),
        // Missing permissions come first; otherwise they sit with the
        // settings below.
        if (state.showsPermissions && state.permissionsNeedAttention)
          const LocalBridgePermissionsCard(),
        if (!firstRunFlow) ...pairingSection,
        SettingsSectionHeader(title: l.localBridgeToolsTitle),
        LocalBridgeToolsCard(
          tools: state.tools,
          loading: state.toolsLoading,
          unsupported: state.toolsUnsupported,
          onRecheck: () => cubit.refreshTools(force: true),
        ),
        if (state.showsPermissions && !state.permissionsNeedAttention)
          const LocalBridgePermissionsCard(),
        LocalBridgeSettingsSection(state: state, onEdit: cubit.edit),
        SettingsGroup(
          children: [
            SettingsNavTile(
              key: const ValueKey('local_bridge_logs_tile'),
              icon: Icons.article_outlined,
              title: Text(l.localBridgeLogsTitle),
              subtitle: l.localBridgeLogsSubtitle,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      LocalBridgeLogsScreen(loadLogs: cubit.loadLogs),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Save the staged settings; say so when nothing waits for a restart (the
/// status card says it otherwise).
Future<void> saveLocalBridgeSettings(BuildContext context) async {
  final cubit = context.read<LocalBridgeCubit>();
  final toast = AppToast.of(context);
  final applied = AppLocalizations.of(context).localBridgeSettingsApplied;
  if (await cubit.save() && !cubit.state.restartRequired) {
    toast
      ..hide()
      ..show(applied);
  }
}

/// [LocalBridgeUnsavedBar] for a page that embeds an inline
/// [LocalBridgeView]; takes no space while nothing is staged.
class LocalBridgeUnsavedBarSlot extends StatelessWidget {
  const LocalBridgeUnsavedBarSlot({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocalBridgeCubit, LocalBridgeState>(
      buildWhen: (previous, current) =>
          previous.hasEdits != current.hasEdits ||
          previous.busy != current.busy,
      builder: (context, state) => state.hasEdits
          ? LocalBridgeUnsavedBar(
              saving: state.busy == LocalBridgeBusy.saving,
              onSave: () => saveLocalBridgeSettings(context),
              onDiscard: context.read<LocalBridgeCubit>().discardEdits,
            )
          : const SizedBox.shrink(),
    );
  }
}

/// Save / discard bar shown while settings have unsaved changes.
class LocalBridgeUnsavedBar extends StatelessWidget {
  const LocalBridgeUnsavedBar({
    super.key,
    required this.saving,
    required this.onSave,
    required this.onDiscard,
  });

  final bool saving;
  final VoidCallback onSave;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    return Material(
      key: const ValueKey('local_bridge_unsaved_bar'),
      color: cs.surfaceContainerHigh,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 12, 10),
          child: Row(
            children: [
              Expanded(child: Text(l.localBridgeUnsavedChanges)),
              TextButton(
                key: const ValueKey('local_bridge_discard_button'),
                onPressed: saving ? null : onDiscard,
                child: Text(l.localBridgeDiscard),
              ),
              const SizedBox(width: 8),
              FilledButton(
                key: const ValueKey('local_bridge_save_button'),
                onPressed: saving ? null : onSave,
                child: Text(l.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
