import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/machine.dart';
import '../../../providers/machine_manager_cubit.dart';
import '../../../services/bridge_service.dart';
import '../../../utils/bridge_url_display.dart';
import '../../../widgets/workspace_pane_chrome.dart';
import '../../local_bridge/local_bridge_screen.dart';
import '../../local_bridge/state/local_bridge_cubit.dart';
import '../../local_bridge/state/local_bridge_state.dart';
import '../../session_list/widgets/machine_edit_sheet.dart';
import '../../session_list/workspace_shell_screen.dart';
import '../models/settings_catalog.dart';
import '../state/settings_state.dart';
import '../widgets/bridge_update_status_tile.dart';
import '../widgets/connected_bridge_tools_card.dart';
import '../widgets/local_url_settings_tile.dart';
import '../widgets/prompt_history_section.dart';
import '../widgets/settings_tiles.dart';
import '../../../widgets/app_toast.dart';

/// Finds the machine that the app is currently pointed at.
MachineWithStatus? activeMachineWithStatus(
  MachineManagerState machineState,
  String? activeMachineId,
) {
  if (activeMachineId == null) return null;
  for (final item in machineState.machines) {
    if (item.machine.id == activeMachineId) return item;
  }
  return null;
}

/// Whether [url] points at the loopback interface of this machine.
bool isLoopbackBridgeUrl(String? url) {
  if (url == null || url.isEmpty) return false;
  final host = Uri.tryParse(url)?.host.toLowerCase();
  return host == '127.0.0.1' || host == 'localhost' || host == '::1';
}

/// Whether the app points at a Bridge on another machine. An SSH tunnel ends
/// on loopback but leads elsewhere.
bool isRemoteBridgeTarget({required String? url, required bool sshEnabled}) =>
    url != null && url.isNotEmpty && (sshEnabled || !isLoopbackBridgeUrl(url));

/// Port of a loopback Bridge [url]; null for any other URL.
int? loopbackBridgePort(String? url) {
  if (!isLoopbackBridgeUrl(url)) return null;
  final uri = Uri.parse(url!);
  return uri.hasPort ? uri.port : null;
}

class ConnectionSettingsSection extends StatelessWidget {
  const ConnectionSettingsSection({
    super.key,
    required this.state,
    required this.visibility,
    required this.onUpdateBridge,
    this.onOpenLocalBridge,
    this.toolsHttpClient,
    this.onCloseSettings,
  });

  /// Leaves Settings after "connect this app" in the merged "Bridge on this
  /// Mac" section.
  final VoidCallback? onCloseSettings;

  final SettingsState state;
  final SettingsVisibility visibility;
  final ValueChanged<MachineWithStatus> onUpdateBridge;

  /// Navigates to the "Bridge on this Mac" Settings category when available;
  /// falls back to pushing [LocalBridgeScreen]. Only used while the app is
  /// pointed at another machine's Bridge: otherwise that Bridge is a section
  /// of this page.
  final VoidCallback? onOpenLocalBridge;

  /// Optional HTTP client override for [ConnectedBridgeToolsCard] (tests).
  final http.Client? toolsHttpClient;

  Future<void> _editConnectedMachine(
    BuildContext context,
    MachineWithStatus machineWithStatus,
  ) async {
    final cubit = context.read<MachineManagerCubit>();
    final apiKey = await cubit.getApiKey(machineWithStatus.machine.id);
    final sshPassword = await cubit.getSshPassword(
      machineWithStatus.machine.id,
    );
    final sshPrivateKey = await cubit.getSshPrivateKey(
      machineWithStatus.machine.id,
    );
    final sshJumpPassword = await cubit.getSshJumpPassword(
      machineWithStatus.machine.id,
    );
    final sshJumpPrivateKey = await cubit.getSshJumpPrivateKey(
      machineWithStatus.machine.id,
    );
    if (!context.mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      constraints: macOSModalBottomSheetConstraints(context),
      backgroundColor: Colors.transparent,
      builder: (_) => MachineEditSheet(
        machine: machineWithStatus.machine,
        existingApiKey: apiKey,
        existingSshPassword: sshPassword,
        existingSshPrivateKey: sshPrivateKey,
        existingSshJumpPassword: sshJumpPassword,
        existingSshJumpPrivateKey: sshJumpPrivateKey,
        onSave:
            ({
              required machine,
              apiKey,
              sshPassword,
              sshPrivateKey,
              sshJumpPassword,
              sshJumpPrivateKey,
            }) async {
              await cubit.updateMachine(
                machine,
                apiKey: apiKey,
                sshPassword: sshPassword,
                sshPrivateKey: sshPrivateKey,
                sshJumpPassword: sshJumpPassword,
                sshJumpPrivateKey: sshJumpPrivateKey,
                clearCredentials:
                    !machine.sshEnabled ||
                    machine.sshAuthType !=
                        machineWithStatus.machine.sshAuthType,
                clearJumpCredentials:
                    machine.sshJumpHost == null ||
                    machine.sshJumpAuthType !=
                        machineWithStatus.machine.sshJumpAuthType,
              );
              await cubit.checkHealth(machine.id);
            },
        onTestConnection: cubit.testConnectionWithCredentials,
      ),
    );
  }

  Future<void> _copyBridgeUrl(BuildContext context, String url) async {
    final display = displayBridgeUrl(url) ?? url;
    await Clipboard.setData(ClipboardData(text: display));
    if (!context.mounted) return;
    final l = AppLocalizations.of(context);
    AppToast.of(context)
      ..hide()
      ..show(l.copiedToClipboard);
  }

  void _disconnectBridge(BuildContext context, BridgeService bridge) {
    bridge.disconnect();
    final shell = WorkspaceShellScreen.maybeOf(context);
    if (shell != null) {
      shell.popCenterOverlay();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final bridge = context.read<BridgeService>();
    final machineManagerCubit = context.watch<MachineManagerCubit>();
    final machineState = machineManagerCubit.state;
    final machineWithStatus = activeMachineWithStatus(
      machineState,
      state.activeMachineId,
    );
    final machine = machineWithStatus?.machine;
    final isUpdating =
        machine != null && machineState.updatingMachineId == machine.id;
    final openLocalBridge =
        onOpenLocalBridge ?? () => openLocalBridgeScreen(context);
    final isLocalLoopback =
        visibility.isMacOS &&
        visibility.bridgeConnected &&
        machine?.sshEnabled != true &&
        isLoopbackBridgeUrl(bridge.lastUrl);
    // "Bridge on this Mac" is a section of this page, not a page to jump to.
    // The page provides the cubit (SettingsCategoryBody).
    final merged = visibility.localBridgeMerged;
    final localCubit = merged ? context.watch<LocalBridgeCubit>() : null;
    // The app is connected to the very Bridge that section manages, so it
    // already shows the version, the folders and the tools.
    final managedHere =
        merged &&
        isLocalLoopback &&
        localCubit!.state.phase == LocalBridgePhase.ready &&
        loopbackBridgePort(bridge.lastUrl) == localCubit.state.port;
    final localStatus = managedHere ? localCubit.state.status : null;
    final canRestartLocal = managedHere && localStatus?.supervised == true;
    final localNotSupervised = managedHere && localStatus?.supervised == false;
    final isRestartingLocal =
        managedHere && localCubit.state.busy == LocalBridgeBusy.restarting;
    final localBusy =
        managedHere && localCubit.state.busy != LocalBridgeBusy.none;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsGroup(
          title: visibility.hasActiveMachine
              ? l.settingsConnectedBridgeSectionTitle
              : null,
          cardKey: const ValueKey('settings_connection_section_card'),
          children: [
            if (visibility.hasActiveMachine)
              SettingsItem(
                id: SettingsEntryIds.bridgeMachine,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SettingsNavTile(
                      key: const ValueKey('settings_bridge_machine_tile'),
                      icon: Icons.computer_rounded,
                      title: Text(l.settingsBridgeMachine),
                      subtitle:
                          machine?.displayName ??
                          (displayBridgeUrl(bridge.lastUrl) ??
                              l.settingsNotConnected),
                      onTap: machineWithStatus == null
                          ? null
                          : () => _editConnectedMachine(
                              context,
                              machineWithStatus,
                            ),
                    ),
                    _ConnectedBridgeActionStrip(
                      canEdit: machineWithStatus != null,
                      canReconnect: bridge.lastUrl != null,
                      canCopyUrl: bridge.lastUrl != null,
                      canDisconnect: visibility.bridgeConnected,
                      onEdit: machineWithStatus == null
                          ? null
                          : () => _editConnectedMachine(
                              context,
                              machineWithStatus,
                            ),
                      onReconnect: bridge.lastUrl == null
                          ? null
                          : () => bridge.connect(bridge.lastUrl!),
                      onCopyUrl: bridge.lastUrl == null
                          ? null
                          : () => _copyBridgeUrl(context, bridge.lastUrl!),
                      onDisconnect: visibility.bridgeConnected
                          ? () => _disconnectBridge(context, bridge)
                          : null,
                    ),
                  ],
                ),
              ),
            if (visibility.isMacOS && !merged)
              SettingsItem(
                id: SettingsEntryIds.localBridge,
                child: SettingsNavTile(
                  key: const ValueKey('settings_local_bridge_tile'),
                  icon: Icons.dns_rounded,
                  title: Text(l.localBridgeTitle),
                  subtitle: l.localBridgeSettingsSubtitle,
                  onTap: openLocalBridge,
                ),
              ),
            if (visibility.hasActiveMachine && visibility.hasBridgeUrl)
              SettingsItem(
                id: SettingsEntryIds.localUrl,
                child: LocalUrlSettingsTile(bridgeUrl: bridge.lastUrl!),
              ),
            if (visibility.hasActiveMachine)
              SettingsItem(
                id: SettingsEntryIds.bridgeUpdate,
                child: BridgeUpdateStatusTile(
                  machineWithStatus: machineWithStatus,
                  isUpdating: isUpdating,
                  latestBridgeVersion: machineState.latestBridgeVersion,
                  isCheckingLatestBridgeVersion:
                      machineState.isCheckingLatestBridgeVersion,
                  latestBridgeVersionError:
                      machineState.latestBridgeVersionError,
                  onRefreshLatestVersion: () => machineManagerCubit
                      .refreshLatestBridgeVersion(forceRefresh: true),
                  onUpdate: machineWithStatus == null
                      ? null
                      : () => onUpdateBridge(machineWithStatus),
                  onRestartLocalBridge: canRestartLocal
                      ? () => confirmLocalBridgeRestart(
                          context,
                          currentVersion:
                              machineWithStatus?.versionInfo?.version ??
                              localStatus?.version,
                          updateTargetVersion:
                              BridgeUpdateStatus.resolveTargetVersion(
                                latestBridgeVersion:
                                    machineState.latestBridgeVersion,
                              ),
                          refreshMachineId: machine?.id,
                        )
                      : null,
                  isRestartingLocalBridge: isRestartingLocal,
                  localBridgeBusy: localBusy,
                  localBridgeNotSupervised: localNotSupervised,
                  onOpenLocalBridge: !isLocalLoopback || canRestartLocal
                      ? null
                      : merged
                      // Fallback when the local Bridge is loading, not
                      // supervised, or too old for admin restart.
                      ? () {
                          final target = GlobalObjectKey(localCubit!)
                              .currentContext;
                          if (target == null) return;
                          Scrollable.ensureVisible(
                            target,
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut,
                          );
                        }
                      : openLocalBridge,
                ),
              ),
          ],
        ),
        if (visibility.bridgeConnected && visibility.hasBridgeUrl)
          SettingsItem(
            id: SettingsEntryIds.bridgeDiagnostics,
            framed: true,
            child: _ConnectedBridgeDiagnosticsCard(
              bridge: bridge,
              machineWithStatus: machineWithStatus,
              managedHere: managedHere,
            ),
          ),
        if (visibility.bridgeConnected &&
            visibility.hasBridgeUrl &&
            !managedHere)
          SettingsItem(
            id: SettingsEntryIds.connectedBridgeTools,
            framed: true,
            child: ConnectedBridgeToolsCard(
              bridge: bridge,
              httpClient: toolsHttpClient,
            ),
          ),
        if (visibility.hasActiveMachine && visibility.promptHistoryAvailable)
          SettingsItem(
            id: SettingsEntryIds.promptHistory,
            framed: true,
            child: PromptHistorySectionSlot(bridgeService: bridge),
          ),
        // Last: it is the longest part of the page, and the only one about
        // running the Bridge rather than this app's connection to it.
        if (merged)
          SettingsItem(
            key: GlobalObjectKey(localCubit!),
            id: SettingsEntryIds.localBridge,
            framed: true,
            child: LocalBridgeView(
              inline: true,
              portLocked: isLocalLoopback,
              connectedHere: isLocalLoopback && visibility.bridgeConnected,
              refreshMachineId: machine?.id,
              onClose: onCloseSettings,
            ),
          ),
      ],
    );
  }
}

class _ConnectedBridgeActionStrip extends StatelessWidget {
  const _ConnectedBridgeActionStrip({
    required this.canEdit,
    required this.canReconnect,
    required this.canCopyUrl,
    required this.canDisconnect,
    required this.onEdit,
    required this.onReconnect,
    required this.onCopyUrl,
    required this.onDisconnect,
  });

  final bool canEdit;
  final bool canReconnect;
  final bool canCopyUrl;
  final bool canDisconnect;
  final VoidCallback? onEdit;
  final VoidCallback? onReconnect;
  final VoidCallback? onCopyUrl;
  final VoidCallback? onDisconnect;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    if (!canEdit && !canReconnect && !canCopyUrl && !canDisconnect) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (canEdit)
            OutlinedButton.icon(
              key: const ValueKey('settings_edit_bridge_button'),
              onPressed: onEdit,
              style: OutlinedButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: Text(l.settingsEditBridgeMachine),
            ),
          if (canReconnect)
            OutlinedButton.icon(
              key: const ValueKey('settings_reconnect_bridge_button'),
              onPressed: onReconnect,
              style: OutlinedButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: Text(l.settingsReconnectBridge),
            ),
          if (canCopyUrl)
            OutlinedButton.icon(
              key: const ValueKey('settings_copy_bridge_url_button'),
              onPressed: onCopyUrl,
              style: OutlinedButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              icon: const Icon(Icons.content_copy_rounded, size: 16),
              label: Text(l.settingsCopyBridgeUrl),
            ),
          if (canDisconnect)
            OutlinedButton.icon(
              key: const ValueKey('settings_disconnect_bridge_button'),
              onPressed: onDisconnect,
              style: OutlinedButton.styleFrom(
                visualDensity: VisualDensity.compact,
                foregroundColor: cs.error,
                side: BorderSide(color: cs.error.withValues(alpha: 0.4)),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              icon: const Icon(Icons.link_off_rounded, size: 16),
              label: Text(l.settingsSwitchBridge),
            ),
        ],
      ),
    );
  }
}

class _ConnectedBridgeDiagnosticsCard extends StatelessWidget {
  const _ConnectedBridgeDiagnosticsCard({
    required this.bridge,
    required this.machineWithStatus,
    this.managedHere = false,
  });

  final BridgeService bridge;
  final MachineWithStatus? machineWithStatus;

  /// "Bridge on this Mac" on the same page shows the version and the
  /// allowed folders (as settings).
  final bool managedHere;

  String _transportLabel(AppLocalizations l) {
    final url = bridge.lastUrl;
    final machine = machineWithStatus?.machine;
    if (machine != null && machine.sshEnabled && isLoopbackBridgeUrl(url)) {
      return l.settingsBridgeTransportSshTunnel;
    }
    if (url != null && url.startsWith('wss://')) {
      return l.settingsBridgeTransportSecure;
    }
    return l.settingsBridgeTransportStandard;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final endpoint = displayBridgeUrl(bridge.lastUrl) ?? bridge.lastUrl ?? '';
    final version =
        bridge.bridgeVersion ?? machineWithStatus?.versionInfo?.version;
    final protocolVersion = bridge.protocolCompatibility?.selectedVersion;
    final allowedDirs = bridge.allowedDirs;

    return SettingsGroup(
      title: l.settingsBridgeDiagnosticsTitle,
      cardKey: const ValueKey('settings_bridge_diagnostics_card'),
      children: [
        _DiagnosticRow(
          label: l.settingsBridgeEndpointLabel,
          value: endpoint,
          monospace: true,
        ),
        _DiagnosticRow(
          label: l.settingsBridgeTransportLabel,
          value: _transportLabel(l),
        ),
        if (version != null && version.isNotEmpty && !managedHere)
          _DiagnosticRow(label: l.version, value: 'v$version', monospace: true),
        if (protocolVersion != null)
          _DiagnosticRow(
            label: l.settingsBridgeProtocolLabel,
            value: 'v$protocolVersion',
            monospace: true,
          ),
        if (!managedHere)
          _DiagnosticRow(
            label: l.settingsBridgeAllowedDirsLabel,
            value: allowedDirs.isEmpty
                ? l.settingsBridgeAllowedDirsAll
                : allowedDirs.join('\n'),
            monospace: allowedDirs.isNotEmpty,
          ),
      ],
    );
  }
}

class _DiagnosticRow extends StatelessWidget {
  const _DiagnosticRow({
    required this.label,
    required this.value,
    this.monospace = false,
  });

  final String label;
  final String value;
  final bool monospace;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SelectableText(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontFamily: monospace ? 'JetBrainsMono' : null,
                fontSize: monospace ? 12.5 : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
