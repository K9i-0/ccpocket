import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/messages.dart';
import '../../../models/usage_summary_items.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/provider_style.dart';
import '../../../widgets/workspace_pane_chrome.dart';
import '../../session_list/widgets/running_sessions_header.dart';
import '../../session_list/widgets/usage_summary.dart';
import '../state/settings_state.dart';

/// Called with the selection to save (null restores the default) and the
/// smart display switch.
typedef UsageSummaryItemsSaved = void Function(
  List<UsageSummaryItem>? items,
  bool smart,
);

/// Shows a bottom sheet to choose which quota windows the session list header
/// shows, with a live preview of that header.
Future<void> showUsageSummaryItemsBottomSheet({
  required BuildContext context,
  required List<UsageInfo> providers,
  required Set<String> hiddenUsageKeys,
  required List<Provider> providerOrder,
  required UsageDisplayMode displayMode,
  required List<UsageSummaryItem>? initialItems,
  required bool initialSmart,
  required UsageSummaryItemsSaved onSaved,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    constraints: macOSModalBottomSheetConstraints(context),
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => UsageSummaryItemsSheetContent(
      providers: providers,
      hiddenUsageKeys: hiddenUsageKeys,
      providerOrder: providerOrder,
      displayMode: displayMode,
      initialItems: initialItems,
      initialSmart: initialSmart,
      onSaved: (items, smart) {
        onSaved(items, smart);
        Navigator.pop(ctx);
      },
    ),
  );
}

class UsageSummaryItemsSheetContent extends StatefulWidget {
  final List<UsageInfo> providers;
  final Set<String> hiddenUsageKeys;
  final List<Provider> providerOrder;
  final UsageDisplayMode displayMode;
  final List<UsageSummaryItem>? initialItems;
  final bool initialSmart;
  final UsageSummaryItemsSaved onSaved;

  const UsageSummaryItemsSheetContent({
    super.key,
    required this.providers,
    required this.hiddenUsageKeys,
    required this.providerOrder,
    required this.displayMode,
    required this.initialItems,
    required this.initialSmart,
    required this.onSaved,
  });

  @override
  State<UsageSummaryItemsSheetContent> createState() =>
      _UsageSummaryItemsSheetContentState();
}

class _UsageSummaryItemsSheetContentState
    extends State<UsageSummaryItemsSheetContent> {
  late final List<UsageSummaryOptionGroup> _groups;
  late final Set<UsageSummaryItem> _defaults;
  late Set<UsageSummaryItem> _selected;
  late bool _smart;

  @override
  void initState() {
    super.initState();
    final visible = [
      for (final info in widget.providers)
        if (info.hasData &&
            !widget.hiddenUsageKeys.contains(info.usageKey) &&
            !widget.hiddenUsageKeys.contains(info.provider))
          info,
    ];
    _defaults = defaultUsageSummaryItems(visible).toSet();
    _selected = {...?widget.initialItems};
    if (widget.initialItems == null) _selected = {..._defaults};
    _smart = widget.initialSmart;
    _groups = buildUsageSummaryOptionGroups(
      providers: widget.providers,
      selection: _selected.toList(),
      hiddenUsageKeys: widget.hiddenUsageKeys,
      providerOrder: widget.providerOrder,
    );
  }

  void _toggle(UsageSummaryItem item, bool selected) {
    HapticFeedback.selectionClick();
    setState(() {
      if (selected) {
        _selected.add(item);
      } else {
        _selected.remove(item);
      }
    });
  }

  /// The selection in the order of the sheet.
  List<UsageSummaryItem> get _orderedSelection => [
    for (final group in _groups)
      for (final window in group.windows)
        if (_selected.contains(
          UsageSummaryItem(usageKey: group.usageKey, window: window),
        ))
          UsageSummaryItem(usageKey: group.usageKey, window: window),
  ];

  void _save() {
    // An untouched default stays "not customized", so it keeps following the
    // tools the Bridge reports.
    final untouched =
        widget.initialItems == null &&
        _selected.length == _defaults.length &&
        _selected.containsAll(_defaults);
    widget.onSaved(untouched ? null : _orderedSelection, _smart);
  }

  void _reset() {
    HapticFeedback.selectionClick();
    widget.onSaved(null, true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final appColors = Theme.of(context).extension<AppColors>();
    final cs = Theme.of(context).colorScheme;
    final handleColor = (appColors?.subtleText ?? cs.onSurfaceVariant)
        .withValues(alpha: 0.3);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.86,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Container(
                width: 32,
                height: 4,
                decoration: BoxDecoration(
                  color: handleColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Row(
              children: [
                Icon(Icons.view_week_outlined, color: cs.primary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l.usageSummaryItemsTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
          ),
          // Pinned above the choices so the effect of each one stays in view.
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: UsageSummaryPreview(
              providers: widget.providers,
              hiddenUsageKeys: widget.hiddenUsageKeys,
              providerOrder: widget.providerOrder,
              displayMode: widget.displayMode,
              items: _orderedSelection,
              smart: _smart,
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: ListView(
              key: const ValueKey('usage_summary_items_list'),
              shrinkWrap: true,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Text(
                    l.usageSummaryItemsDescription,
                    style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                  ),
                ),
                SwitchListTile.adaptive(
                  key: const ValueKey('usage_summary_smart_toggle'),
                  secondary: Icon(Icons.auto_awesome_outlined, size: 20),
                  title: Text(l.usageSummarySmartTitle),
                  subtitle: Text(l.usageSummarySmartDescription),
                  value: _smart,
                  onChanged: (value) {
                    HapticFeedback.selectionClick();
                    setState(() => _smart = value);
                  },
                ),
                if (_groups.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      l.settingsUsageNoData,
                      style: TextStyle(
                        fontSize: 13,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                for (final group in _groups)
                  _UsageSummaryGroupRow(
                    group: group,
                    selected: _selected,
                    onToggle: _toggle,
                  ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: TextButton(
                      key: const ValueKey('usage_summary_items_reset_button'),
                      onPressed: _reset,
                      child: Text(l.usageSummaryItemsReset),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const ValueKey('usage_summary_items_save_button'),
                onPressed: _save,
                child: Text(l.save),
              ),
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
        ],
      ),
    );
  }
}

/// The Running header of the session list as it will look with [items],
/// laid out at the width the list currently has so that an overfull selection
/// shrinks here the same way it does there. It spans the sheet edge to edge:
/// on a phone the list is as wide as the sheet, and any margin here would
/// make the preview shrink more than the list does.
class UsageSummaryPreview extends StatelessWidget {
  final List<UsageInfo> providers;
  final Set<String> hiddenUsageKeys;
  final List<Provider> providerOrder;
  final UsageDisplayMode displayMode;
  final List<UsageSummaryItem> items;
  final bool smart;

  const UsageSummaryPreview({
    super.key,
    required this.providers,
    required this.hiddenUsageKeys,
    required this.providerOrder,
    required this.displayMode,
    required this.items,
    required this.smart,
  });

  /// Horizontal padding of the session list around its header.
  static const _listPadding = 12.0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final appColors = Theme.of(context).extension<AppColors>()!;
    final hasSummary = resolveUsageSummary(
      providers,
      items: items,
      smart: smart,
      hiddenUsageKeys: hiddenUsageKeys,
      providerOrder: providerOrder,
    ).isNotEmpty;
    final listWidth = RunningSessionsHeader.lastListWidth;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            l.usageSummaryPreviewLabel,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
              color: cs.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 6),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: listWidth == null
                ? double.infinity
                : listWidth + _listPadding * 2,
          ),
          child: Container(
            key: const ValueKey('usage_summary_preview'),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: _listPadding),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              border: Border.symmetric(
                horizontal: BorderSide(color: cs.outlineVariant),
              ),
            ),
            child: ExcludeSemantics(
              child: RunningSessionsHeader(
                label: l.running,
                emptyLabel: l.noActiveSessions,
                color: appColors.statusOnline,
                showEmptyMessage: false,
                usageSummary: hasSummary
                    ? UsageSummary(
                        providers: providers,
                        displayMode: displayMode,
                        hiddenUsageKeys: hiddenUsageKeys,
                        items: items,
                        smart: smart,
                        providerOrder: providerOrder,
                      )
                    : null,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _UsageSummaryGroupRow extends StatelessWidget {
  final UsageSummaryOptionGroup group;
  final Set<UsageSummaryItem> selected;
  final void Function(UsageSummaryItem item, bool selected) onToggle;

  const _UsageSummaryGroupRow({
    required this.group,
    required this.selected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final provider = group.provider;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (provider != null)
                ProviderIcon(
                  provider,
                  size: 18,
                  color: providerStyleFor(context, provider).foreground,
                )
              else
                Icon(Icons.code, size: 18, color: cs.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  group.label,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final window in group.windows)
                _UsageSummaryWindowChip(
                  item: UsageSummaryItem(
                    usageKey: group.usageKey,
                    window: window,
                  ),
                  selected: selected,
                  onToggle: onToggle,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UsageSummaryWindowChip extends StatelessWidget {
  final UsageSummaryItem item;
  final Set<UsageSummaryItem> selected;
  final void Function(UsageSummaryItem item, bool selected) onToggle;

  const _UsageSummaryWindowChip({
    required this.item,
    required this.selected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      key: ValueKey('usage_summary_item_chip_${item.usageKey}_${item.window}'),
      label: Text(usageWindowLabel(item.window)),
      selected: selected.contains(item),
      onSelected: (value) => onToggle(item, value),
    );
  }
}
