import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/messages.dart';
import '../../../models/usage_summary_items.dart';
import '../../../models/usage_visibility.dart';
import '../../../services/bridge_service.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/provider_style.dart';
import '../models/usage_pace.dart';
import '../state/settings_cubit.dart';
import '../state/settings_state.dart';
import 'usage_summary_items_bottom_sheet.dart';
import 'usage_visibility_bottom_sheet.dart';

/// Settings セクション: Claude / Codex のプラン利用量表示
class UsageSection extends StatefulWidget {
  final BridgeService bridgeService;

  /// Hides the "Usage" label when the page title already says it.
  final bool showTitle;

  /// Renders without outer cards, for use inside another card.
  final bool embedded;
  const UsageSection({
    super.key,
    required this.bridgeService,
    this.showTitle = true,
    this.embedded = false,
  });

  @override
  State<UsageSection> createState() => _UsageSectionState();
}

class _UsageSectionState extends State<UsageSection> {
  static const _autoRefreshCooldown = Duration(minutes: 2);

  List<UsageInfo>? _providers;
  bool _loading = false;
  StreamSubscription<UsageResultMessage>? _sub;
  StreamSubscription<BridgeConnectionState>? _connSub;
  StreamSubscription<AntigravityCatalogMessage>? _antigravitySub;
  DateTime? _lastFetchAt;

  /// Antigravity's settings. They tell how it is signed in, which decides the
  /// hint shown while it has no plan usage to show.
  AntigravitySettings? _antigravity;

  /// All providers with usage data or errors reported by the Bridge, in
  /// [providerOrder], before applying the user's visibility filter.
  List<UsageInfo> _allProvidersIn(List<Provider> providerOrder) {
    final providers = _providers;
    if (providers == null) return const [];
    return visibleUsageInfos(
      providers,
      includeErrors: true,
      providerOrder: providerOrder,
    );
  }

  @override
  void initState() {
    super.initState();
    final cached = widget.bridgeService.lastUsageResult;
    if (widget.bridgeService.isConnected && cached != null) {
      _providers = cached.providers;
    }
    _sub = widget.bridgeService.usageResults.listen((msg) {
      if (mounted) {
        setState(() {
          _providers = msg.providers;
          _loading = false;
        });
      }
    });
    if (widget.bridgeService.isConnected) {
      _antigravity = widget.bridgeService.antigravityCatalog;
    }
    _antigravitySub = widget.bridgeService.antigravityCatalogResults.listen((
      msg,
    ) {
      final catalog = msg.catalog;
      if (mounted && catalog != null) setState(() => _antigravity = catalog);
    });
    _connSub = widget.bridgeService.connectionStatus.listen((state) {
      if (mounted && state == BridgeConnectionState.connected) {
        _fetchUsage(onlyIfMissing: true);
      }
    });
    _fetchUsage(onlyIfMissing: true);
  }

  @override
  void dispose() {
    _sub?.cancel();
    _connSub?.cancel();
    _antigravitySub?.cancel();
    super.dispose();
  }

  void _fetchUsage({bool onlyIfMissing = false, bool force = false}) {
    if (!widget.bridgeService.isConnected) return;
    if (_loading) return;
    if (!force && onlyIfMissing && _providers != null) return;

    final now = DateTime.now();
    if (!force &&
        _lastFetchAt != null &&
        now.difference(_lastFetchAt!) < _autoRefreshCooldown) {
      return;
    }

    _lastFetchAt = now;
    setState(() => _loading = true);
    // Antigravity's quota comes from its CLI, which is only asked when a
    // person taps refresh; otherwise the Bridge returns its last reading.
    widget.bridgeService.requestUsage(refreshAntigravity: force);
    widget.bridgeService.requestAntigravityCatalog();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final usageDisplayMode = context.select(
      (SettingsCubit cubit) => cubit.state.usageDisplayMode,
    );
    final hiddenUsageKeys = context.select(
      (SettingsCubit cubit) => cubit.state.hiddenUsageKeys,
    );
    // Tools follow the order of the new session sheet.
    final providerOrder = context
        .select(
          (SettingsCubit cubit) => usageProviderOrder(
            cubit.state.newSessionTabs,
            antigravity: cubit.state.showAntigravityTab,
          ).map((provider) => provider.value).join(','),
        )
        .split(',')
        .map(Provider.fromValue)
        .nonNulls
        .toList();
    final allProviders = _allProvidersIn(providerOrder);
    final visibleProviders = visibleUsageInfos(
      allProviders,
      hiddenUsageKeys: hiddenUsageKeys,
      includeErrors: true,
      providerOrder: providerOrder,
    );
    final hasSummaryChoices = allProviders.any(
      (info) => info.hasData && !isUsageInfoHidden(info, hiddenUsageKeys),
    );
    bool isAntigravity(UsageInfo info) =>
        info.provider == Provider.antigravity.value;
    final hasAnyAntigravityUsage = allProviders.any(isAntigravity);
    final antigravity = widget.bridgeService.supportsAntigravityCatalog
        ? _antigravity
        : null;
    final showAntigravityHint =
        antigravity != null &&
        !hasAnyAntigravityUsage &&
        !hiddenUsageKeys.contains(Provider.antigravity.value);
    final visibilityItems = buildUsageVisibilityItems(
      providers: allProviders,
      hiddenUsageKeys: hiddenUsageKeys,
      hasAntigravityCatalog: antigravity != null,
    );
    final allFilteredOut =
        visibleProviders.isEmpty &&
        !showAntigravityHint &&
        (allProviders.isNotEmpty ||
            (antigravity != null &&
                hiddenUsageKeys.contains(Provider.antigravity.value)));
    final hasGroupLabels = visibleProviders.any(
      (info) => info.compactGroupLabel != null,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: widget.embedded
              ? const EdgeInsets.fromLTRB(18, 6, 8, 2)
              : const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: widget.showTitle
                    ? Text(
                        l.settingsUsageSectionTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                          color: cs.onSurfaceVariant,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              _UsageDisplayModeButton(mode: usageDisplayMode),
              if (visibilityItems.isNotEmpty) ...[
                const SizedBox(width: 4),
                _UsageVisibilityButton(
                  hasHidden: hiddenUsageKeys.isNotEmpty,
                  onPressed: () => showUsageVisibilityBottomSheet(
                    context: context,
                    items: visibilityItems,
                    initialHiddenKeys: hiddenUsageKeys,
                    onSaved: context.read<SettingsCubit>().setHiddenUsageKeys,
                  ),
                ),
              ],
              if (hasSummaryChoices) ...[
                _UsageSummaryItemsButton(
                  onPressed: () {
                    final cubit = context.read<SettingsCubit>();
                    showUsageSummaryItemsBottomSheet(
                      context: context,
                      providers: allProviders,
                      hiddenUsageKeys: hiddenUsageKeys,
                      providerOrder: providerOrder,
                      displayMode: usageDisplayMode,
                      initialItems: cubit.state.usageSummaryItems,
                      initialSmart: cubit.state.usageSummarySmart,
                      onSaved: (items, smart) {
                        cubit.setUsageSummaryItems(items);
                        cubit.setUsageSummarySmart(smart);
                      },
                    );
                  },
                ),
              ],
              const SizedBox(width: 8),
              if (_loading)
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: cs.onSurfaceVariant,
                  ),
                )
              else
                GestureDetector(
                  onTap: () => _fetchUsage(force: true),
                  child: Icon(
                    Icons.refresh,
                    size: 18,
                    color: cs.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        if (visibleProviders.isNotEmpty)
          for (final (index, info) in visibleProviders.indexed) ...[
            if (index > 0) SizedBox(height: widget.embedded ? 4 : 8),
            // The compact rows of Antigravity carry only their group names,
            // so one heading above the first of them names the provider.
            if (widget.embedded &&
                isAntigravity(info) &&
                !visibleProviders.take(index).any(isAntigravity))
              const _UsageContainer(
                key: ValueKey('usage_antigravity_heading'),
                embedded: true,
                child: _AntigravityHeading(embedded: true),
              ),
            _UsageContainer(
              key: ValueKey('usage_card_${info.usageKey}'),
              embedded: widget.embedded,
              child: widget.embedded
                  ? _CompactProviderUsage(
                      info: info,
                      displayMode: usageDisplayMode,
                      underHeading: isAntigravity(info),
                      // Group names are longer than provider names. Widen the
                      // column for every row so the bars stay aligned.
                      providerLabelWidth: hasGroupLabels ? 80 : 60,
                      // Widen labels for every provider together so the bars
                      // stay aligned when a model row (e.g. Fable) is shown.
                      windowLabelWidth:
                          visibleProviders.any((p) => p.modelWindows.isNotEmpty)
                          ? 40
                          : 22,
                    )
                  : _ProviderUsageTile(
                      info: info,
                      displayMode: usageDisplayMode,
                    ),
            ),
          ]
        else if (_providers == null)
          _UsageContainer(
            key: const ValueKey('usage_card_placeholder'),
            embedded: widget.embedded,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: _loading
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: cs.onSurfaceVariant,
                        ),
                      )
                    : Text(
                        AppLocalizations.of(context).usageFetchFailed,
                        style: TextStyle(
                          fontSize: 13,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
              ),
            ),
          )
        else if (allFilteredOut)
          _UsageContainer(
            key: const ValueKey('usage_card_all_hidden'),
            embedded: widget.embedded,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l.settingsUsageAllHidden,
                style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
              ),
            ),
          )
        else
          _UsageContainer(
            key: const ValueKey('usage_card_placeholder'),
            embedded: widget.embedded,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l.settingsUsageNoData,
                style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
              ),
            ),
          ),
        // Without plan usage, Antigravity still gets a line saying why.
        if (showAntigravityHint) ...[
          SizedBox(height: widget.embedded ? 4 : 8),
          _UsageContainer(
            key: const ValueKey('usage_antigravity_heading'),
            embedded: widget.embedded,
            child: _AntigravityHeading(
              embedded: widget.embedded,
              hint: antigravity.authMode == 'api_key'
                  ? l.antigravityUsageApiKeyNote
                  : widget.bridgeService.supportsAntigravityUsage
                  ? l.antigravityUsageRefreshHint
                  : l.antigravityUsagePlanNote,
            ),
          ),
        ],
      ],
    );
  }
}

/// The Antigravity name above its quota groups, or above [hint] when it has
/// no plan usage to show.
class _AntigravityHeading extends StatelessWidget {
  const _AntigravityHeading({required this.embedded, this.hint});

  final bool embedded;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Padding(
      padding: embedded
          ? const EdgeInsets.only(bottom: 4)
          : const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            Provider.antigravity.label,
            style: embedded
                ? theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  )
                : TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
          ),
          if (hint case final hint?) ...[
            const SizedBox(height: 2),
            Text(
              hint,
              key: const ValueKey('usage_antigravity_hint'),
              style: TextStyle(
                fontSize: 11,
                color: cs.onSurfaceVariant.withValues(alpha: 0.8),
                height: 1.3,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _UsageContainer extends StatelessWidget {
  const _UsageContainer({
    super.key,
    required this.embedded,
    required this.child,
  });

  final bool embedded;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (embedded) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: child,
      );
    }
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: child,
    );
  }
}

class _UsageDisplayModeButton extends StatelessWidget {
  final UsageDisplayMode mode;

  const _UsageDisplayModeButton({required this.mode});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    final label = switch (mode) {
      UsageDisplayMode.remaining => l.usageDisplayModeRemaining,
      UsageDisplayMode.used => l.usageDisplayModeUsed,
    };

    return Tooltip(
      message: label,
      child: TextButton(
        key: const ValueKey('usage_display_mode_button'),
        onPressed: context.read<SettingsCubit>().toggleUsageDisplayMode,
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 28),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          foregroundColor: cs.onSurfaceVariant,
          visualDensity: VisualDensity.compact,
          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        child: Text(label),
      ),
    );
  }
}

class _UsageVisibilityButton extends StatelessWidget {
  final bool hasHidden;
  final VoidCallback onPressed;

  const _UsageVisibilityButton({
    required this.hasHidden,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    return Tooltip(
      message: l.usageVisibilityButtonTooltip,
      child: IconButton(
        key: const ValueKey('usage_visibility_button'),
        onPressed: onPressed,
        icon: Icon(
          Icons.tune_rounded,
          size: 18,
          color: hasHidden ? cs.primary : cs.onSurfaceVariant,
        ),
        style: IconButton.styleFrom(
          padding: const EdgeInsets.all(4),
          minimumSize: const Size(28, 28),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
        ),
      ),
    );
  }
}

class _UsageSummaryItemsButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _UsageSummaryItemsButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    return Tooltip(
      message: l.usageSummaryItemsTitle,
      child: IconButton(
        key: const ValueKey('usage_summary_items_button'),
        onPressed: onPressed,
        icon: Icon(
          Icons.view_week_outlined,
          size: 18,
          color: cs.onSurfaceVariant,
        ),
        style: IconButton.styleFrom(
          padding: const EdgeInsets.all(4),
          minimumSize: const Size(28, 28),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
        ),
      ),
    );
  }
}

class _ProviderUsageTile extends StatelessWidget {
  final UsageInfo info;
  final UsageDisplayMode displayMode;
  const _ProviderUsageTile({required this.info, required this.displayMode});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final provider = Provider.fromValue(info.provider);
    final providerName = provider?.label ?? info.provider;
    final providerLabel = info.groupLabel == null
        ? providerName
        : '$providerName · ${info.groupLabel}';
    final providerIcon = provider == null
        ? Icon(Icons.code, size: 20, color: cs.primary)
        : ProviderIcon(
            provider,
            size: 20,
            color: providerStyleFor(context, provider).foreground,
          );

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              providerIcon,
              const SizedBox(width: 8),
              Text(
                providerLabel,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (info.hasError)
            Text(
              info.error!,
              style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
            )
          else ...[
            if (info.fiveHour != null)
              _UsageBar(
                label: AppLocalizations.of(context).usageFiveHour,
                window: info.fiveHour!,
                windowDuration: const Duration(hours: 5),
                displayMode: displayMode,
              ),
            if (info.fiveHour != null && info.sevenDay != null)
              const SizedBox(height: 10),
            if (info.sevenDay != null)
              _UsageBar(
                label: AppLocalizations.of(context).usageSevenDay,
                window: info.sevenDay!,
                windowDuration: const Duration(days: 7),
                displayMode: displayMode,
              ),
            for (final window in info.modelWindows) ...[
              const SizedBox(height: 10),
              _UsageBar(
                key: ValueKey('usage_model_window_${window.label}'),
                label: window.label,
                window: window,
                windowDuration: const Duration(days: 7),
                displayMode: displayMode,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _UsageBar extends StatefulWidget {
  final String label;
  final UsageWindow window;
  final Duration windowDuration;
  final UsageDisplayMode displayMode;
  const _UsageBar({
    super.key,
    required this.label,
    required this.window,
    required this.windowDuration,
    required this.displayMode,
  });

  @override
  State<_UsageBar> createState() => _UsageBarState();
}

class _UsageBarState extends State<_UsageBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late double _oldPct;
  late double _newPct;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _oldPct = _targetPct;
    _newPct = _oldPct;
    // Show initial value immediately without animation
    _controller.value = 1.0;
  }

  @override
  void didUpdateWidget(covariant _UsageBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final incoming = _targetPct;
    if (incoming != _newPct) {
      _oldPct = _currentPct;
      _newPct = incoming;
      _controller
        ..reset()
        ..forward();
    }
  }

  double get _currentPct {
    final curved = Curves.easeInOut.transform(_controller.value);
    return _oldPct + (_newPct - _oldPct) * curved;
  }

  double get _targetPct {
    final used = widget.window.utilization.clamp(0, 100).toDouble();
    return switch (widget.displayMode) {
      UsageDisplayMode.remaining => 100 - used,
      UsageDisplayMode.used => used,
    };
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    final resetDt = widget.window.resetsAtDateTime;
    final resetTimeStr = resetDt != null ? _formatResetTime(resetDt) : null;
    final resetDisplay = resetDt != null
        ? (resetTimeStr != null
              ? l.usageResetAt(resetTimeStr)
              : l.usageAlreadyReset)
        : null;
    final pace = UsagePace.calculate(
      window: widget.window,
      windowDuration: widget.windowDuration,
    );
    final expectedMarker = _expectedMarker(pace, widget.displayMode);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final pct = _currentPct;
        final barColor = _barColor(cs, pct);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  widget.label,
                  style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                ),
                const Spacer(),
                Text(
                  '${pct.toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: barColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 1),
            _MarkedBar(
              value: pct / 100,
              marker: expectedMarker,
              color: barColor,
              backgroundColor: cs.surfaceContainerHighest,
              radius: 4,
            ),
            if (resetDisplay != null) ...[
              Text(
                resetDisplay,
                style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
              ),
            ],
            if (pace?.isReliable ?? false) ...[
              const SizedBox(height: 6),
              _UsagePaceIndicator(pace: pace!),
            ],
          ],
        );
      },
    );
  }

  Color _barColor(ColorScheme cs, double pct) {
    return switch (widget.displayMode) {
      UsageDisplayMode.used =>
        pct >= 90
            ? cs.error
            : pct >= 70
            ? Colors.orange
            : cs.primary,
      UsageDisplayMode.remaining =>
        pct <= 10
            ? cs.error
            : pct <= 30
            ? Colors.orange
            : cs.primary,
    };
  }

  String? _formatResetTime(DateTime dt) {
    final now = DateTime.now();
    final local = dt.toLocal();
    final diff = local.difference(now);

    if (diff.isNegative) return null;

    final days = diff.inDays;
    final hours = diff.inHours.remainder(24);
    final minutes = diff.inMinutes % 60;

    final timeStr =
        '${local.month}/${local.day} ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';

    if (days > 0) {
      return '$timeStr (${days}d${hours > 0 ? '${hours}h' : ''}${minutes > 0 ? '${minutes}m' : ''})';
    }
    if (hours > 0) {
      return '$timeStr (${hours}h${minutes > 0 ? '${minutes}m' : ''})';
    }
    return '$timeStr (${minutes}m)';
  }
}

class _UsagePaceIndicator extends StatelessWidget {
  final UsagePace pace;

  const _UsagePaceIndicator({required this.pace});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final appColors = Theme.of(context).extension<AppColors>();
    final color = _paceColor(cs, appColors, pace.stage);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 2,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(_paceIcon(pace.stage), size: 14, color: color),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      _paceStageLabel(l, pace.stage),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                l.usagePaceExpected(pace.expectedUsedPercent.round()),
                style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            _projectionLabel(l, pace),
            style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

String _paceStageLabel(AppLocalizations l, UsagePaceStage stage) {
  return switch (stage) {
    UsagePaceStage.onTrack => l.usagePaceOnTrack,
    UsagePaceStage.slightlyAhead => l.usagePaceSlightlyAhead,
    UsagePaceStage.ahead => l.usagePaceAhead,
    UsagePaceStage.farAhead => l.usagePaceFarAhead,
    UsagePaceStage.slightlyBehind => l.usagePaceSlightlyBehind,
    UsagePaceStage.behind => l.usagePaceBehind,
    UsagePaceStage.farBehind => l.usagePaceFarBehind,
  };
}

String _projectionLabel(AppLocalizations l, UsagePace pace) {
  if (pace.actualUsedPercent >= 100) return l.usagePaceAtLimit;
  if (pace.willLastToReset) return l.usagePaceWillLast;
  final timeUntilLimit = pace.timeUntilLimit;
  if (timeUntilLimit == null) return l.usagePaceWillLast;
  return l.usagePaceRunsOutIn(_formatCompactDuration(timeUntilLimit));
}

String _formatCompactDuration(Duration duration) {
  if (duration < const Duration(minutes: 1)) return '<1m';
  final days = duration.inDays;
  final hours = duration.inHours.remainder(24);
  final minutes = duration.inMinutes.remainder(60);
  if (days > 0) return '${days}d${hours > 0 ? ' ${hours}h' : ''}';
  if (duration.inHours > 0) {
    return '${duration.inHours}h${minutes > 0 ? ' ${minutes}m' : ''}';
  }
  return '${duration.inMinutes}m';
}

Color _paceColor(ColorScheme cs, AppColors? appColors, UsagePaceStage stage) {
  return switch (stage) {
    UsagePaceStage.onTrack => appColors?.statusOnline ?? cs.secondary,
    UsagePaceStage.slightlyAhead => cs.tertiary,
    UsagePaceStage.ahead || UsagePaceStage.farAhead => cs.error,
    UsagePaceStage.slightlyBehind ||
    UsagePaceStage.behind ||
    UsagePaceStage.farBehind => cs.secondary,
  };
}

IconData _paceIcon(UsagePaceStage stage) {
  return switch (stage) {
    UsagePaceStage.onTrack => Icons.check_circle_outline,
    UsagePaceStage.slightlyAhead ||
    UsagePaceStage.ahead ||
    UsagePaceStage.farAhead => Icons.trending_up,
    UsagePaceStage.slightlyBehind ||
    UsagePaceStage.behind ||
    UsagePaceStage.farBehind => Icons.trending_down,
  };
}

/// Dense provider usage for the settings status card: one bar row per window
/// with a short reset / pace line underneath.
class _CompactProviderUsage extends StatelessWidget {
  const _CompactProviderUsage({
    required this.info,
    required this.displayMode,
    required this.windowLabelWidth,
    required this.providerLabelWidth,
    this.underHeading = false,
  });

  final UsageInfo info;
  final UsageDisplayMode displayMode;
  final double windowLabelWidth;
  final double providerLabelWidth;

  /// A heading above already names the provider; the row is labeled with its
  /// quota group instead.
  final bool underHeading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final providerLabel = underHeading
        ? info.compactGroupLabel ?? ''
        : Provider.fromValue(info.provider)?.label ?? info.provider;
    final labelWidth = windowLabelWidth;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: providerLabelWidth,
          child: Padding(
            // Group names sit lower to share the baseline of the window label.
            padding: EdgeInsets.only(top: underHeading ? 2 : 1, right: 4),
            // Shrinks a name that does not fit (larger system text, a longer
            // group name from the CLI) instead of cutting it off.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                providerLabel,
                maxLines: 1,
                style: underHeading
                    ? TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurfaceVariant,
                      )
                    : theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
              ),
            ),
          ),
        ),
        Expanded(
          child: info.hasError
              ? Text(
                  info.error!,
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (info.fiveHour != null)
                      _CompactWindowRow(
                        label: '5h',
                        labelWidth: labelWidth,
                        window: info.fiveHour!,
                        windowDuration: const Duration(hours: 5),
                        displayMode: displayMode,
                      ),
                    if (info.sevenDay != null)
                      _CompactWindowRow(
                        label: '1w',
                        labelWidth: labelWidth,
                        window: info.sevenDay!,
                        windowDuration: const Duration(days: 7),
                        displayMode: displayMode,
                      ),
                    for (final window in info.modelWindows)
                      _CompactWindowRow(
                        key: ValueKey('usage_model_window_${window.label}'),
                        label: window.label,
                        labelWidth: labelWidth,
                        window: window,
                        windowDuration: const Duration(days: 7),
                        displayMode: displayMode,
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _CompactWindowRow extends StatelessWidget {
  const _CompactWindowRow({
    super.key,
    required this.label,
    required this.labelWidth,
    required this.window,
    required this.windowDuration,
    required this.displayMode,
  });

  final String label;
  final double labelWidth;
  final UsageWindow window;
  final Duration windowDuration;
  final UsageDisplayMode displayMode;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final appColors = theme.extension<AppColors>();
    final used = window.utilization.clamp(0, 100).toDouble();
    final shown = displayMode == UsageDisplayMode.remaining ? 100 - used : used;
    final barColor = used >= 90
        ? cs.error
        : used >= 70
        ? Colors.orange
        : cs.primary;
    final pace = UsagePace.calculate(
      window: window,
      windowDuration: windowDuration,
    );
    final reliablePace = (pace?.isReliable ?? false) ? pace : null;
    final expectedMarker = _expectedMarker(pace, displayMode);

    final resetsAt = window.resetsAtDateTime;
    final untilReset = resetsAt?.difference(DateTime.now());
    final resetText = untilReset == null
        ? null
        : untilReset.isNegative
        ? l.usageAlreadyReset
        : l.usageCompactResetIn(_formatCompactDuration(untilReset));
    final subtle = TextStyle(fontSize: 11, color: cs.onSurfaceVariant);

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox(
                width: labelWidth,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
              Expanded(
                child: _MarkedBar(
                  value: shown / 100,
                  marker: expectedMarker,
                  color: barColor,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                // Wide enough for "100%" in the system UI font.
                width: 46,
                child: Text(
                  '${shown.round()}%',
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: barColor,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          if (resetText != null || reliablePace != null)
            Padding(
              padding: EdgeInsets.only(left: labelWidth, top: 2),
              child: Text.rich(
                TextSpan(
                  children: [
                    if (resetText != null) TextSpan(text: resetText),
                    if (resetText != null && reliablePace != null)
                      const TextSpan(text: ' · '),
                    if (reliablePace != null) ...[
                      TextSpan(
                        text: _paceStageLabel(l, reliablePace.stage),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: _paceColor(cs, appColors, reliablePace.stage),
                        ),
                      ),
                      if (_compactProjection(l, reliablePace)
                          case final projection?)
                        TextSpan(text: ' ($projection)'),
                    ],
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: subtle,
              ),
            ),
        ],
      ),
    );
  }
}

/// Only the urgent projections are spelled out; "will last" is implied by
/// the pace label.
String? _compactProjection(AppLocalizations l, UsagePace pace) {
  if (pace.actualUsedPercent >= 100) return l.usagePaceAtLimit;
  if (pace.willLastToReset) return null;
  final timeUntilLimit = pace.timeUntilLimit;
  if (timeUntilLimit == null) return null;
  return l.usageCompactRunsOutIn(_formatCompactDuration(timeUntilLimit));
}

/// Where linear consumption would put the bar now, as a 0-1 fraction of the
/// shown scale. Null while the pace is not reliable yet.
double? _expectedMarker(UsagePace? pace, UsageDisplayMode displayMode) {
  if (pace == null || !pace.isReliable) return null;
  final expected = displayMode == UsageDisplayMode.remaining
      ? 100 - pace.expectedUsedPercent
      : pace.expectedUsedPercent;
  return (expected / 100).clamp(0, 1).toDouble();
}

/// Progress bar with a tick showing where linear usage would be now.
class _MarkedBar extends StatelessWidget {
  const _MarkedBar({
    required this.value,
    required this.color,
    this.marker,
    this.backgroundColor,
    this.radius = 99,
  });

  final double value;
  final double? marker;
  final Color color;
  final Color? backgroundColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      height: 12,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          return Stack(
            alignment: Alignment.centerLeft,
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: LinearProgressIndicator(
                  value: value.clamp(0, 1).toDouble(),
                  minHeight: 6,
                  color: color,
                  backgroundColor:
                      backgroundColor ?? cs.onSurface.withValues(alpha: 0.08),
                ),
              ),
              if (marker != null)
                Positioned(
                  left: (width * marker!.clamp(0, 1)) - 1,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    key: const ValueKey('usage_expected_marker'),
                    width: 2,
                    decoration: BoxDecoration(
                      color: cs.onSurface.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
