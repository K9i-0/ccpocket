import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/messages.dart';
import '../../../models/usage_visibility.dart';
import '../../../services/bridge_service.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/provider_style.dart';
import '../../settings/state/settings_state.dart';

/// Compact plan usage for the Running header, fed by the Bridge usage stream.
class UsageStreamSummary extends StatelessWidget {
  final BridgeService bridgeService;
  final UsageDisplayMode displayMode;
  final Set<String> hiddenUsageKeys;
  final VoidCallback? onTap;

  const UsageStreamSummary({
    super.key,
    required this.bridgeService,
    required this.displayMode,
    this.hiddenUsageKeys = const {},
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UsageResultMessage>(
      stream: bridgeService.usageResults,
      initialData: bridgeService.lastUsageResult,
      builder: (context, snapshot) {
        final providers = usageSummaryProviders(
          snapshot.data?.providers ?? const [],
          hiddenUsageKeys: hiddenUsageKeys,
        );
        if (providers.isEmpty) return const SizedBox.shrink();
        return UsageSummary(
          providers: providers,
          displayMode: displayMode,
          hiddenUsageKeys: hiddenUsageKeys,
          onTap: onTap,
        );
      },
    );
  }
}

/// Providers the Bridge reports usage for (`get_usage`), in display order.
const usageProviders = [Provider.claude, Provider.codex, Provider.antigravity];

/// Entries with usage data, in display order (Claude, Codex, Antigravity),
/// excluding entries hidden by [hiddenUsageKeys].
/// Antigravity has several quota groups; when multiple are visible, the
/// summary prefers the Gemini one (its own models), and the settings card
/// shows them all.
List<UsageInfo> usageSummaryProviders(
  List<UsageInfo> providers, {
  Set<String> hiddenUsageKeys = const {},
}) {
  return [
    for (final provider in usageProviders)
      ...() {
        final entries = providers
            .where(
              (usage) =>
                  usage.provider == provider.value &&
                  usage.hasData &&
                  !isUsageInfoHidden(usage, hiddenUsageKeys),
            )
            .toList();
        if (provider != Provider.antigravity || entries.length <= 1) {
          return entries;
        }
        final gemini = entries.where(
          (usage) => usage.label?.toLowerCase().contains('gemini') ?? false,
        );
        return [gemini.isEmpty ? entries.first : gemini.first];
      }(),
  ];
}

/// Compact usage summary on a single line. Each provider shows one window:
/// 5h by default, or 1w once the weekly quota is exhausted (see
/// [usageSummaryWindow]); tapping opens the settings card with
/// every window. Regardless of how many providers are visible, each provider
/// uses the compact icon + percentage + short bar layout sharing one mode
/// label ("Remaining  [Claude] 5h 80% ▬  [Codex] 1w 42% ▬"). Screen readers
/// still hear every window.
class UsageSummary extends StatelessWidget {
  final List<UsageInfo> providers;
  final UsageDisplayMode displayMode;
  final Set<String> hiddenUsageKeys;
  final VoidCallback? onTap;

  const UsageSummary({
    super.key,
    required this.providers,
    required this.displayMode,
    this.hiddenUsageKeys = const {},
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final modeLabel = switch (displayMode) {
      UsageDisplayMode.remaining => l.usageDisplayModeRemaining,
      UsageDisplayMode.used => l.usageDisplayModeUsed,
    };
    final visible = usageSummaryProviders(
      providers,
      hiddenUsageKeys: hiddenUsageKeys,
    );
    if (visible.isEmpty) return const SizedBox.shrink();
    final labelStyle = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );

    final semanticsLabel = [
      modeLabel,
      for (final usage in visible)
        [
          _providerLabel(usage),
          ..._semanticMetrics(usage, displayMode),
        ].join(' '),
    ].join(', ');

    final Widget content = Row(
      key: const ValueKey('usage_summary'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(modeLabel, style: labelStyle),
        for (final usage in visible) ...[
          const SizedBox(width: 8),
          _ProviderUsageLine(
            key: ValueKey('usage_summary_${usage.provider}'),
            usage: usage,
            displayMode: displayMode,
            label: _providerLabel(usage),
            fontSize: 11,
          ),
        ],
      ],
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const ValueKey('usage_summary_button'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Semantics(
          container: true,
          button: onTap != null,
          excludeSemantics: true,
          label: semanticsLabel,
          hint: onTap == null ? null : l.usageOpenSettingsHint,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: content,
          ),
        ),
      ),
    );
  }
}

class _ProviderUsageLine extends StatelessWidget {
  final UsageInfo usage;
  final UsageDisplayMode displayMode;
  final String label;
  final double fontSize;

  const _ProviderUsageLine({
    super.key,
    required this.usage,
    required this.displayMode,
    required this.label,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final selected = usageSummaryWindow(usage);
    final provider = Provider.fromValue(usage.provider);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (provider != null)
          ProviderIcon(
            provider,
            key: ValueKey('usage_summary_icon_${usage.provider}'),
            size: fontSize + 2,
            color: providerStyleFor(context, provider).foreground,
          )
        else
          Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        SizedBox(width: provider != null ? 3 : 6),
        _UsageMetric(
          key: ValueKey('${usage.provider}_usage_${selected.label}_indicator'),
          label: selected.label,
          window: selected.window,
          displayMode: displayMode,
          fontSize: fontSize,
          barWidth: 14,
        ),
      ],
    );
  }
}

/// Remaining percentage at or below which a window is shown as a warning.
const double _warningRemainingPercent = 30;
const double _criticalRemainingPercent = 10;

/// Window shown in the compact summary. 5h is the default because it moves
/// fastest. Switch to 1w only once it is exhausted: sessions then stop even
/// with 5h left, and showing that 5h would make the stop look unexplained.
({String label, UsageWindow window}) usageSummaryWindow(UsageInfo usage) {
  final fiveHour = usage.fiveHour;
  final sevenDay = usage.sevenDay;
  if (fiveHour == null) return (label: '1w', window: sevenDay!);
  if (sevenDay != null && _remainingPercent(sevenDay) <= 0) {
    return (label: '1w', window: sevenDay);
  }
  return (label: '5h', window: fiveHour);
}

double _remainingPercent(UsageWindow window) =>
    100 - window.utilization.clamp(0, 100).toDouble();

class _UsageMetric extends StatelessWidget {
  final String label;
  final UsageWindow window;
  final UsageDisplayMode displayMode;
  final double fontSize;
  final double barWidth;

  const _UsageMetric({
    super.key,
    required this.label,
    required this.window,
    required this.displayMode,
    required this.fontSize,
    this.barWidth = 24,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = _displayPercentage(window, displayMode);
    final color = _indicatorColor(context, percentage, displayMode);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label ${percentage.toStringAsFixed(0)}%',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 4),
        SizedBox(
          width: barWidth,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: percentage / 100,
              minHeight: 4,
              backgroundColor: Theme.of(context)
                  .colorScheme
                  .surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ),
      ],
    );
  }
}

String _providerLabel(UsageInfo usage) {
  return Provider.fromValue(usage.provider)?.label ?? usage.provider;
}

List<String> _semanticMetrics(
  UsageInfo usage,
  UsageDisplayMode displayMode,
) => [
  if (usage.fiveHour != null)
    '5h ${_displayPercentage(usage.fiveHour!, displayMode).toStringAsFixed(0)}%',
  if (usage.sevenDay != null)
    '1w ${_displayPercentage(usage.sevenDay!, displayMode).toStringAsFixed(0)}%',
];

double _displayPercentage(UsageWindow window, UsageDisplayMode displayMode) {
  final remaining = _remainingPercent(window);
  return switch (displayMode) {
    UsageDisplayMode.remaining => remaining,
    UsageDisplayMode.used => 100 - remaining,
  };
}

Color _indicatorColor(
  BuildContext context,
  double percentage,
  UsageDisplayMode displayMode,
) {
  final colorScheme = Theme.of(context).colorScheme;
  final appColors = Theme.of(context).extension<AppColors>()!;
  return switch (displayMode) {
    UsageDisplayMode.used =>
      percentage >= 100 - _criticalRemainingPercent
          ? colorScheme.error
          : percentage >= 100 - _warningRemainingPercent
          ? Colors.orange
          : appColors.statusOnline,
    UsageDisplayMode.remaining =>
      percentage <= _criticalRemainingPercent
          ? colorScheme.error
          : percentage <= _warningRemainingPercent
          ? Colors.orange
          : appColors.statusOnline,
  };
}
