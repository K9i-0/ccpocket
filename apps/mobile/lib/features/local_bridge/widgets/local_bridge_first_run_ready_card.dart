import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../settings/widgets/settings_tiles.dart';
import '../state/local_bridge_state.dart';

/// Highlighted next-step banner shown at the top of the management screen
/// during first-run setup once the local Bridge is running.
class LocalBridgeFirstRunReadyCard extends StatelessWidget {
  const LocalBridgeFirstRunReadyCard({
    super.key,
    required this.busy,
    this.onConnectHere,
  });

  final LocalBridgeBusy busy;
  final VoidCallback? onConnectHere;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final busyChanging =
        busy == LocalBridgeBusy.restarting || busy == LocalBridgeBusy.stopping;

    return SettingsCard(
      key: const ValueKey('local_bridge_first_run_ready_card'),
      child: Container(
        decoration: BoxDecoration(
          color: cs.primaryContainer.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(18),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.check_circle_rounded, color: cs.primary, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l.localBridgeFirstRunReadyTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l.localBridgeFirstRunReadyBody,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
            if (onConnectHere != null && !busyChanging) ...[
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.icon(
                  key: const ValueKey('local_bridge_connect_here_button'),
                  onPressed: onConnectHere,
                  icon: const Icon(Icons.login_rounded, size: 18),
                  label: Text(l.localBridgeFirstRunConnectHere),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
