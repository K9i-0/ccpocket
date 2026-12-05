import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/logo_style.dart';
import '../../../models/machine.dart';
import '../../../models/messages.dart';
import '../../../models/protocol_version.dart';
import '../../../utils/platform_helper.dart';
import '../../demo/demo_screen.dart';
import '../../local_bridge/local_bridge_screen.dart';
import 'bridge_auth_required_card.dart';
import 'machine_list.dart';
import 'protocol_incompatibility_card.dart';
import '../../../widgets/sozoro_logo.dart';

class ConnectForm extends StatelessWidget {
  final VoidCallback onScanQrCode;
  final VoidCallback? onConnectFromClipboard;
  final VoidCallback? onViewSetupGuide;

  // Machine management
  final List<MachineWithStatus> machines;
  final String? startingMachineId;
  final String? updatingMachineId;
  final String? latestBridgeVersion;
  final ValueChanged<MachineWithStatus>? onConnectToMachine;
  final ValueChanged<MachineWithStatus>? onStartMachine;
  final ValueChanged<MachineWithStatus>? onEditMachine;
  final ValueChanged<MachineWithStatus>? onDeleteMachine;
  final ValueChanged<MachineWithStatus>? onToggleFavorite;
  final ValueChanged<MachineWithStatus>? onUpdateMachine;
  final ValueChanged<MachineWithStatus>? onStopMachine;
  final VoidCallback? onAddMachine;
  final VoidCallback? onRefreshMachines;
  final ProtocolCompatibility? protocolCompatibility;

  /// Set when the last Bridge rejected this app's API key.
  final BridgeAuthRejection? authRejection;

  /// Whether to offer the screen that manages the Bridge on this Mac;
  /// defaults to the platform (tests override it).
  final bool? showLocalBridge;

  /// Style of the logo above the title.
  final LogoStyle logoStyle;

  /// Tap on the logo (the hidden way into the debug screen).
  final VoidCallback? onLogoTap;

  const ConnectForm({
    super.key,
    required this.onScanQrCode,
    this.onConnectFromClipboard,
    this.onViewSetupGuide,
    // Machine management
    this.machines = const [],
    this.startingMachineId,
    this.updatingMachineId,
    this.latestBridgeVersion,
    this.onConnectToMachine,
    this.onStartMachine,
    this.onEditMachine,
    this.onDeleteMachine,
    this.onToggleFavorite,
    this.onUpdateMachine,
    this.onStopMachine,
    this.onAddMachine,
    this.onRefreshMachines,
    this.protocolCompatibility,
    this.authRejection,
    this.showLocalBridge,
    this.logoStyle = LogoStyle.standard,
    this.onLogoTap,
  });

  /// The saved machine the rejected connection belongs to, if any.
  MachineWithStatus? _machineFor(BridgeAuthRejection rejection) {
    for (final entry in machines) {
      if (entry.machine.host == rejection.host &&
          (rejection.port == null || entry.machine.port == rejection.port)) {
        return entry;
      }
    }
    return null;
  }

  bool get _hasMachineHandlers =>
      onConnectToMachine != null &&
      onStartMachine != null &&
      onEditMachine != null &&
      onDeleteMachine != null &&
      onAddMachine != null;

  bool get _isMobile => !kIsWeb && !isDesktopPlatform;

  bool get _showLocalBridge => showLocalBridge ?? isMacOSPlatform;

  @override
  Widget build(BuildContext context) {
    final logo = GestureDetector(
      key: const ValueKey('connect_hero_logo'),
      behavior: HitTestBehavior.opaque,
      onTap: onLogoTap,
      child: _LaptopLogo(style: logoStyle),
    );
    final statusCards = _ConnectStatusCards(
      authRejection: authRejection,
      rejectedMachine: authRejection == null
          ? null
          : _machineFor(authRejection!),
      protocolCompatibility: protocolCompatibility,
      isMobile: _isMobile,
      showLocalBridge: _showLocalBridge,
      onScanQrCode: onScanQrCode,
      onEditMachine: onEditMachine,
    );

    if (machines.isEmpty && _isMobile) {
      return _MobileFirstRunConnectView(
        logo: logo,
        statusCards: statusCards,
        onScanQrCode: onScanQrCode,
        onConnectFromClipboard: onConnectFromClipboard,
        onViewSetupGuide: onViewSetupGuide,
        onAddMachine: onAddMachine,
      );
    }

    if (machines.isEmpty && _showLocalBridge) {
      return _MacFirstRunConnectView(
        logo: logo,
        statusCards: statusCards,
        onViewSetupGuide: onViewSetupGuide,
        onAddMachine: onAddMachine,
      );
    }

    return _ReturningConnectView(
      logo: logo,
      statusCards: statusCards,
      isMobile: _isMobile,
      showLocalBridge: _showLocalBridge,
      hasMachineHandlers: _hasMachineHandlers,
      machines: machines,
      startingMachineId: startingMachineId,
      updatingMachineId: updatingMachineId,
      latestBridgeVersion: latestBridgeVersion,
      onConnectToMachine: onConnectToMachine,
      onStartMachine: onStartMachine,
      onEditMachine: onEditMachine,
      onDeleteMachine: onDeleteMachine,
      onToggleFavorite: onToggleFavorite,
      onUpdateMachine: onUpdateMachine,
      onStopMachine: onStopMachine,
      onAddMachine: onAddMachine,
      onRefreshMachines: onRefreshMachines,
      onScanQrCode: onScanQrCode,
      onConnectFromClipboard: onConnectFromClipboard,
      onViewSetupGuide: onViewSetupGuide,
    );
  }
}

/// A laptop with the logo on its screen: the computer the app connects to.
class _LaptopLogo extends StatelessWidget {
  const _LaptopLogo({required this.style});

  final LogoStyle style;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 124,
          height: 82,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: color, width: 3),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(10),
              bottom: Radius.circular(3),
            ),
          ),
          child: SozoroLogo(size: 46, style: style),
        ),
        const SizedBox(height: 3),
        Container(
          width: 156,
          height: 7,
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(2),
              bottom: Radius.circular(7),
            ),
          ),
        ),
      ],
    );
  }
}

class _ConnectHeroHeader extends StatelessWidget {
  const _ConnectHeroHeader({
    required this.logo,
    required this.title,
    this.subtitle,
  });

  final Widget logo;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Column(
      children: [
        logo,
        const SizedBox(height: 18),
        Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant,
              height: 1.45,
            ),
          ),
        ],
      ],
    );
  }
}

class _ConnectStatusCards extends StatelessWidget {
  const _ConnectStatusCards({
    required this.authRejection,
    required this.rejectedMachine,
    required this.protocolCompatibility,
    required this.isMobile,
    required this.showLocalBridge,
    required this.onScanQrCode,
    required this.onEditMachine,
  });

  final BridgeAuthRejection? authRejection;
  final MachineWithStatus? rejectedMachine;
  final ProtocolCompatibility? protocolCompatibility;
  final bool isMobile;
  final bool showLocalBridge;
  final VoidCallback onScanQrCode;
  final ValueChanged<MachineWithStatus>? onEditMachine;

  @override
  Widget build(BuildContext context) {
    final hasRejection = authRejection != null;
    final hasIncompatibility =
        protocolCompatibility != null && !protocolCompatibility!.isCompatible;
    if (!hasRejection && !hasIncompatibility) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (authRejection case final rejection?) ...[
          BridgeAuthRequiredCard(
            rejection: rejection,
            onScanQrCode: isMobile ? onScanQrCode : null,
            // A Bridge on this Mac can be paired from its management
            // screen, without the terminal command.
            onOpenLocalBridge:
                showLocalBridge &&
                    const {
                      'localhost',
                      '127.0.0.1',
                      '::1',
                      '[::1]',
                    }.contains(rejection.host.toLowerCase())
                ? () => openLocalBridgeFromList(context)
                : null,
            onEnterApiKey: switch ((rejectedMachine, onEditMachine)) {
              (final machine?, final onEdit?) => () => onEdit(machine),
              _ => null,
            },
          ),
          const SizedBox(height: 16),
        ],
        if (protocolCompatibility case final compatibility?
            when !compatibility.isCompatible) ...[
          ProtocolIncompatibilityCard(compatibility: compatibility),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}

class _MobileFirstRunConnectView extends StatelessWidget {
  const _MobileFirstRunConnectView({
    required this.logo,
    required this.statusCards,
    required this.onScanQrCode,
    required this.onConnectFromClipboard,
    required this.onViewSetupGuide,
    required this.onAddMachine,
  });

  final Widget logo;
  final Widget statusCards;
  final VoidCallback onScanQrCode;
  final VoidCallback? onConnectFromClipboard;
  final VoidCallback? onViewSetupGuide;
  final VoidCallback? onAddMachine;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ConnectHeroHeader(
                logo: logo,
                title: l.onboardingWelcomeTitle,
                subtitle: l.onboardingWelcomeSubtitle,
              ),
              const SizedBox(height: 24),
              statusCards,
              if (onViewSetupGuide != null) ...[
                _MobileSetupHostCard(onViewSetupGuide: onViewSetupGuide!),
                const SizedBox(height: 20),
                Text(
                  l.onboardingAlreadyReadyLabel,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              _PrimaryScanQrButton(onPressed: onScanQrCode, emphasized: true),
              if (onConnectFromClipboard != null) ...[
                const SizedBox(height: 10),
                _ClipboardConnectButton(onPressed: onConnectFromClipboard!),
              ],
              if (_showDemoEntry) ...[
                const SizedBox(height: 10),
                const _DemoTryButton(fullWidth: true),
              ],
              if (onAddMachine != null) ...[
                const SizedBox(height: 12),
                _ManualAddMachineButton(onPressed: onAddMachine!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MobileSetupHostCard extends StatelessWidget {
  const _MobileSetupHostCard({required this.onViewSetupGuide});

  final VoidCallback onViewSetupGuide;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      key: const ValueKey('onboarding_setup_host_card'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark
            ? cs.primary.withValues(alpha: 0.14)
            : cs.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? cs.primary.withValues(alpha: 0.48)
              : cs.primary.withValues(alpha: 0.32),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: cs.primary,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.laptop_mac_rounded, size: 13, color: cs.onPrimary),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    l.onboardingMacRecommendedBadge,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: cs.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l.onboardingSetupHostTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l.onboardingSetupHostSubtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const ValueKey('setup_guide_button'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                backgroundColor: cs.primary,
                foregroundColor: cs.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: onViewSetupGuide,
              icon: const Icon(Icons.auto_awesome_rounded, size: 18),
              label: Text(
                l.onboardingOpenSetupGuide,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MacFirstRunConnectView extends StatelessWidget {
  const _MacFirstRunConnectView({
    required this.logo,
    required this.statusCards,
    required this.onViewSetupGuide,
    required this.onAddMachine,
  });

  final Widget logo;
  final Widget statusCards;
  final VoidCallback? onViewSetupGuide;
  final VoidCallback? onAddMachine;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ConnectHeroHeader(
                logo: logo,
                title: l.onboardingWelcomeTitle,
                subtitle: l.onboardingMacWelcomeSubtitle,
              ),
              const SizedBox(height: 24),
              const _MacFirstRunHeroCard(),
              const SizedBox(height: 16),
              statusCards,
              // Connecting to another machine is a normal path on the Mac, so
              // it sits right under the hero.
              if (onAddMachine != null) ...[
                _ManualAddMachineButton(
                  onPressed: onAddMachine!,
                  outlined: true,
                ),
                const SizedBox(height: 10),
              ],
              if (onViewSetupGuide != null)
                _SetupGuideTextButton(onPressed: onViewSetupGuide!),
            ],
          ),
        ),
      ),
    );
  }
}

class _MacFirstRunHeroCard extends StatelessWidget {
  const _MacFirstRunHeroCard();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      key: const ValueKey('onboarding_mac_hero_card'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark
            ? cs.primary.withValues(alpha: 0.14)
            : cs.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? cs.primary.withValues(alpha: 0.48)
              : cs.primary.withValues(alpha: 0.32),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.laptop_mac_rounded, size: 20, color: cs.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.onboardingMacHeroTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l.onboardingMacHeroSubtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const ValueKey('connect_local_bridge_button'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                backgroundColor: cs.primary,
                foregroundColor: cs.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () => openLocalBridgeFromList(context),
              icon: const Icon(Icons.dns_rounded),
              label: Text(
                l.localBridgeTitle,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReturningConnectView extends StatelessWidget {
  const _ReturningConnectView({
    required this.logo,
    required this.statusCards,
    required this.isMobile,
    required this.showLocalBridge,
    required this.hasMachineHandlers,
    required this.machines,
    required this.startingMachineId,
    required this.updatingMachineId,
    required this.latestBridgeVersion,
    required this.onConnectToMachine,
    required this.onStartMachine,
    required this.onEditMachine,
    required this.onDeleteMachine,
    required this.onToggleFavorite,
    required this.onUpdateMachine,
    required this.onStopMachine,
    required this.onAddMachine,
    required this.onRefreshMachines,
    required this.onScanQrCode,
    required this.onConnectFromClipboard,
    required this.onViewSetupGuide,
  });

  final Widget logo;
  final Widget statusCards;
  final bool isMobile;
  final bool showLocalBridge;
  final bool hasMachineHandlers;
  final List<MachineWithStatus> machines;
  final String? startingMachineId;
  final String? updatingMachineId;
  final String? latestBridgeVersion;
  final ValueChanged<MachineWithStatus>? onConnectToMachine;
  final ValueChanged<MachineWithStatus>? onStartMachine;
  final ValueChanged<MachineWithStatus>? onEditMachine;
  final ValueChanged<MachineWithStatus>? onDeleteMachine;
  final ValueChanged<MachineWithStatus>? onToggleFavorite;
  final ValueChanged<MachineWithStatus>? onUpdateMachine;
  final ValueChanged<MachineWithStatus>? onStopMachine;
  final VoidCallback? onAddMachine;
  final VoidCallback? onRefreshMachines;
  final VoidCallback onScanQrCode;
  final VoidCallback? onConnectFromClipboard;
  final VoidCallback? onViewSetupGuide;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _ConnectHeroHeader(logo: logo, title: l.connectToBridgeServer),
          if (showLocalBridge) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const ValueKey('connect_local_bridge_button'),
              onPressed: () => openLocalBridgeFromList(context),
              icon: const Icon(Icons.dns_rounded),
              label: Text(l.localBridgeTitle),
            ),
          ],
          if (_showDemoEntry) ...[
            const SizedBox(height: 16),
            const _DemoTryButton(fullWidth: false),
          ],
          const SizedBox(height: 24),
          statusCards,
          // Machines section (favorites + recent)
          if (hasMachineHandlers) ...[
            MachineList(
              machines: machines,
              startingMachineId: startingMachineId,
              updatingMachineId: updatingMachineId,
              latestBridgeVersion: latestBridgeVersion,
              onConnect: onConnectToMachine!,
              onStart: onStartMachine!,
              onEdit: onEditMachine!,
              onDelete: onDeleteMachine!,
              onToggleFavorite: onToggleFavorite,
              onUpdate: onUpdateMachine,
              onStop: onStopMachine,
              onAddMachine: onAddMachine!,
              onRefresh: onRefreshMachines,
            ),
          ],
          const SizedBox(height: 24),
          if (isMobile) ...[
            _PrimaryScanQrButton(onPressed: onScanQrCode, emphasized: false),
            if (onConnectFromClipboard != null) ...[
              const SizedBox(height: 10),
              _ClipboardConnectButton(onPressed: onConnectFromClipboard!),
            ],
            const SizedBox(height: 16),
          ],
          if (onViewSetupGuide != null)
            _SetupGuideTextButton(onPressed: onViewSetupGuide!),
        ],
      ),
    );
  }
}

class _PrimaryScanQrButton extends StatelessWidget {
  const _PrimaryScanQrButton({
    required this.onPressed,
    required this.emphasized,
  });

  final VoidCallback onPressed;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;

    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        key: const ValueKey('scan_qr_button'),
        style: FilledButton.styleFrom(
          minimumSize: const Size(double.infinity, 52),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          backgroundColor: cs.surfaceContainerHigh,
          foregroundColor: cs.onSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: emphasized
                  ? cs.primary.withValues(alpha: 0.45)
                  : cs.outlineVariant,
            ),
          ),
          elevation: 0,
        ),
        onPressed: onPressed,
        icon: Icon(Icons.qr_code_scanner, color: cs.primary),
        label: Text(
          l.scanQrCode,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _ClipboardConnectButton extends StatelessWidget {
  const _ClipboardConnectButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        key: const ValueKey('clipboard_connect_button'),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          side: BorderSide(color: cs.outlineVariant),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: onPressed,
        icon: const Icon(Icons.content_paste_go_rounded, size: 19),
        label: Text(
          l.clipboardConnectButton,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

/// The offline demo exists for App Store review and shows little of the real
/// app, so only iOS (iPhone and iPad) offers it.
bool get _showDemoEntry =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

class _DemoTryButton extends StatelessWidget {
  const _DemoTryButton({required this.fullWidth});

  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final button = OutlinedButton.icon(
      key: const ValueKey('demo_try_button'),
      style: fullWidth
          ? OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            )
          : null,
      onPressed: () => Navigator.of(context)
          .push<void>(MaterialPageRoute(builder: (_) => const DemoScreen())),
      icon: const Icon(Icons.play_circle_outline),
      label: Text(l.demoTry),
    );

    if (!fullWidth) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}

class _SetupGuideTextButton extends StatelessWidget {
  const _SetupGuideTextButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;

    return TextButton.icon(
      key: const ValueKey('setup_guide_button'),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onPressed,
      icon: Icon(Icons.lightbulb_outline, size: 20, color: cs.primary),
      label: Text(
        l.setupGuide,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _ManualAddMachineButton extends StatelessWidget {
  const _ManualAddMachineButton({
    required this.onPressed,
    this.outlined = false,
  });

  final VoidCallback onPressed;

  /// Renders a full-width neutral outlined button instead of a muted link.
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;

    if (outlined) {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          key: const ValueKey('onboarding_manual_add_machine_button'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 48),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            foregroundColor: cs.onSurface,
            side: BorderSide(color: cs.outlineVariant),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: onPressed,
          icon: Icon(Icons.tune_rounded, size: 19, color: cs.onSurfaceVariant),
          label: Text(
            l.onboardingAddMachineManually,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      );
    }

    return TextButton.icon(
      key: const ValueKey('onboarding_manual_add_machine_button'),
      style: TextButton.styleFrom(
        foregroundColor: cs.onSurfaceVariant,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onPressed,
      icon: const Icon(Icons.tune_rounded, size: 17),
      label: Text(
        l.onboardingAddMachineManually,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 13),
      ),
    );
  }
}
