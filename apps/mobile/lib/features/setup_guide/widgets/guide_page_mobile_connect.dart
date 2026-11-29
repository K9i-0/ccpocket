import 'package:material_ui/material_ui.dart';

import '../../../constants/app_constants.dart';
import '../../../l10n/app_localizations.dart';
import 'guide_components.dart';
import 'guide_page.dart';

/// Mobile Step 3 (final step): Connect directly via QR code or copied link,
/// with optional expandable Tailscale and manual/SSH instructions.
class GuidePageMobileConnect extends StatelessWidget {
  const GuidePageMobileConnect({
    super.key,
    required this.totalSteps,
    required this.onGetStarted,
    this.onScanQrCode,
    this.onConnectFromClipboard,
  });

  final int totalSteps;
  final VoidCallback onGetStarted;
  final VoidCallback? onScanQrCode;
  final VoidCallback? onConnectFromClipboard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);

    return GuidePage(
      icon: Icons.qr_code_scanner_rounded,
      title: l.guideConnectionTitle,
      subtitle: l.guideConnectionDescription,
      stepIndex: totalSteps,
      totalSteps: totalSteps,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GuideCard(
            highlighted: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (onScanQrCode != null) ...[
                  FilledButton.icon(
                    key: const ValueKey('guide_scan_qr_button'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                    ),
                    onPressed: onScanQrCode,
                    icon: const Icon(Icons.qr_code_scanner_rounded),
                    label: Text(l.guideReadyScanQr),
                  ),
                  if (onConnectFromClipboard != null) ...[
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      key: const ValueKey('guide_clipboard_connect_button'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 44),
                      ),
                      onPressed: onConnectFromClipboard,
                      icon: const Icon(
                        Icons.content_paste_go_rounded,
                        size: 18,
                      ),
                      label: Text(l.clipboardConnectButton),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l.guideClipboardHint,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 6),
                  TextButton(
                    key: const ValueKey('guide_ready_later_button'),
                    onPressed: onGetStarted,
                    child: Text(l.guideReadyLater),
                  ),
                ] else ...[
                  if (onConnectFromClipboard != null) ...[
                    OutlinedButton.icon(
                      key: const ValueKey('guide_clipboard_connect_button'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 44),
                      ),
                      onPressed: onConnectFromClipboard,
                      icon: const Icon(
                        Icons.content_paste_go_rounded,
                        size: 18,
                      ),
                      label: Text(l.clipboardConnectButton),
                    ),
                    const SizedBox(height: 10),
                  ],
                  FilledButton.icon(
                    key: const ValueKey('guide_ready_start_button'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                    ),
                    onPressed: onGetStarted,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(l.guideReadyStart),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          GuideExpandableSection(
            toggleKey: const ValueKey('guide_tailscale_toggle'),
            icon: Icons.vpn_lock_rounded,
            title: l.guideTailscaleSectionTitle,
            child: const GuideTailscaleSteps(),
          ),
          const SizedBox(height: 10),
          GuideExpandableSection(
            toggleKey: const ValueKey('guide_manual_connect_toggle'),
            icon: Icons.tune_rounded,
            title: l.guideManualConnectToggle,
            child: Text(
              l.guideConnectionManualDescription,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: 14),
          const GuideDocsLinkButton(),
          const SizedBox(height: 6),
          Text(
            l.guideReadyHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Reusable Tailscale remote-access steps used on both mobile and desktop.
class GuideTailscaleSteps extends StatelessWidget {
  const GuideTailscaleSteps({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.guideTailscaleDescription,
          style: theme.textTheme.bodySmall?.copyWith(
            color: cs.onSurfaceVariant,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 14),
        GuideNumberedStep(number: 1, title: l.guideTailscaleStep1),
        const SizedBox(height: 10),
        GuideNumberedStep(number: 2, title: l.guideTailscaleStep2),
        const SizedBox(height: 10),
        GuideNumberedStep(number: 3, title: l.guideTailscaleStep3),
        const SizedBox(height: 14),
        GuideCopyableBox(
          value: AppConstants.tailscaleUrl,
          displayValue: 'tailscale.com',
          copyLabel: l.guideCopyLink,
          copyButtonKey: const ValueKey('guide_tailscale_copy_link_button'),
          openUrl: AppConstants.tailscaleUrl,
          openLabel: l.guideTailscaleWebsite,
          openButtonKey: const ValueKey('guide_tailscale_open_button'),
        ),
      ],
    );
  }
}
