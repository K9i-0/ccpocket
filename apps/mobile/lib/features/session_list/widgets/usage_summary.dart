import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/messages.dart';
import '../../../models/usage_summary_items.dart';
import '../../../services/bridge_service.dart';
import '../../../theme/provider_style.dart';
import '../../../theme/usage_level_color.dart';
import '../../settings/state/settings_state.dart';

/// Compact plan usage for the Running header, fed by the Bridge usage stream.
class UsageStreamSummary extends StatelessWidget {
  final BridgeService bridgeService;
  final UsageDisplayMode displayMode;
  final Set<String> hiddenUsageKeys;
  final List<UsageSummaryItem>? items;
  final bool smart;
  final List<Provider> providerOrder;
  final VoidCallback? onTap;

  const UsageStreamSummary({
    super.key,
    required this.bridgeService,
    required this.displayMode,
    this.hiddenUsageKeys = const {},
    this.items,
    this.smart = true,
    this.providerOrder = Provider.values,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UsageResultMessage>(
      stream: bridgeService.usageResults,
      initialData: bridgeService.lastUsageResult,
      builder: (context, snapshot) => UsageSummary(
        providers: snapshot.data?.providers ?? const [],
        displayMode: displayMode,
        hiddenUsageKeys: hiddenUsageKeys,
        items: items,
        smart: smart,
        providerOrder: providerOrder,
        onTap: onTap,
      ),
    );
  }
}

/// Compact usage summary on a single line
/// ("[Claude] 5h 80% ▬ Fable 72% ▬  [Codex] 1w 42% ▬"). Which windows appear
/// is resolved by [resolveUsageSummary] from the saved [items]; tapping opens
/// the settings card with every window. The mode (remaining or used) is not
/// written out: the bars and the low-quota colors carry it, and screen readers
/// still hear it. The line scales down when it does not fit. Renders nothing
/// when no window is shown.
class UsageSummary extends StatelessWidget {
  final List<UsageInfo> providers;
  final UsageDisplayMode displayMode;
  final Set<String> hiddenUsageKeys;

  /// Saved selection, or null for the default (see [resolveUsageSummary]).
  final List<UsageSummaryItem>? items;
  final bool smart;
  final List<Provider> providerOrder;
  final VoidCallback? onTap;

  const UsageSummary({
    super.key,
    required this.providers,
    required this.displayMode,
    this.hiddenUsageKeys = const {},
    this.items,
    this.smart = true,
    this.providerOrder = Provider.values,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final modeLabel = switch (displayMode) {
      UsageDisplayMode.remaining => l.usageDisplayModeRemaining,
      UsageDisplayMode.used => l.usageDisplayModeUsed,
    };
    final entries = resolveUsageSummary(
      providers,
      items: items,
      smart: smart,
      hiddenUsageKeys: hiddenUsageKeys,
      providerOrder: providerOrder,
    );
    if (entries.isEmpty) return const SizedBox.shrink();
    final semanticsLabel = [
      modeLabel,
      for (final entry in entries)
        [_entryLabel(entry), ..._semanticMetrics(entry, displayMode)].join(' '),
    ].join(', ');

    final Widget content = Row(
      key: const ValueKey('usage_summary'),
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, entry) in entries.indexed) ...[
          if (index > 0) const SizedBox(width: 8),
          _ProviderUsageLine(
            key: ValueKey('usage_summary_${entry.info.usageKey}'),
            entry: entry,
            displayMode: displayMode,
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
  final UsageSummaryEntry entry;
  final UsageDisplayMode displayMode;
  final double fontSize;

  const _ProviderUsageLine({
    super.key,
    required this.entry,
    required this.displayMode,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final usage = entry.info;
    final provider = Provider.fromValue(usage.provider);
    final textStyle = TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final groupLabel = entry.showGroupLabel ? usage.compactGroupLabel : null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (provider != null)
          ProviderIcon(
            provider,
            key: ValueKey('usage_summary_icon_${usage.usageKey}'),
            size: fontSize + 2,
            color: providerStyleFor(context, provider).foreground,
          )
        else
          Text(_providerLabel(usage), style: textStyle),
        if (groupLabel != null) ...[
          const SizedBox(width: 3),
          Text(groupLabel, style: textStyle),
        ],
        for (final (index, metric) in entry.metrics.indexed) ...[
          SizedBox(
            width: index > 0
                ? 6
                : provider != null && groupLabel == null
                ? 3
                : 6,
          ),
          _UsageMetric(
            key: ValueKey('${usage.usageKey}_usage_${metric.label}_indicator'),
            label: metric.label,
            window: metric.window,
            displayMode: displayMode,
            fontSize: fontSize,
            barWidth: 14,
          ),
        ],
      ],
    );
  }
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
    final level = usageLevelFor(window.utilization.toDouble());
    final color = usageLevelColor(context, level);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: '$label '),
              TextSpan(
                text: '${percentage.toStringAsFixed(0)}%',
                // A window running low shows its number in the color of its
                // bar, which is too short to show on its own when little is
                // left.
                style: level == UsageLevel.normal
                    ? null
                    : TextStyle(color: color),
              ),
            ],
          ),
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

String _entryLabel(UsageSummaryEntry entry) {
  final group = entry.showGroupLabel ? entry.info.groupLabel : null;
  final provider = _providerLabel(entry.info);
  return group == null ? provider : '$provider $group';
}

/// Screen readers hear the 5h and 1w windows whichever are shown, then the
/// model windows that are shown.
List<String> _semanticMetrics(
  UsageSummaryEntry entry,
  UsageDisplayMode displayMode,
) {
  String describe(String label, UsageWindow window) =>
      '$label ${_displayPercentage(window, displayMode).toStringAsFixed(0)}%';
  final usage = entry.info;
  return [
    if (usage.fiveHour != null) describe('5h', usage.fiveHour!),
    if (usage.sevenDay != null) describe('1w', usage.sevenDay!),
    for (final metric in entry.metrics)
      if (metric.id != usageWindowFiveHour && metric.id != usageWindowSevenDay)
        describe(metric.label, metric.window),
  ];
}

double _displayPercentage(UsageWindow window, UsageDisplayMode displayMode) {
  final remaining = _remainingPercent(window);
  return switch (displayMode) {
    UsageDisplayMode.remaining => remaining,
    UsageDisplayMode.used => 100 - remaining,
  };
}
