import 'dart:convert';

import 'messages.dart';
import 'new_session_tab.dart';
import 'usage_visibility.dart';

/// Window ids used by [UsageSummaryItem.window].
const usageWindowFiveHour = '5h';
const usageWindowSevenDay = '1w';
const _modelWindowPrefix = 'model:';

/// Window id of a model-scoped weekly window (e.g. `model:Fable`).
String usageModelWindowId(String label) => '$_modelWindowPrefix$label';

/// Short label shown next to the percentage (`5h`, `1w`, `Fable`).
String usageWindowLabel(String window) => window.startsWith(_modelWindowPrefix)
    ? window.substring(_modelWindowPrefix.length)
    : window;

/// One quota window the user picked for the session list summary: a window
/// ([usageWindowFiveHour], [usageWindowSevenDay] or a model window id) of the
/// usage entry [usageKey] (see [UsageInfo.usageKey]).
class UsageSummaryItem {
  final String usageKey;
  final String window;

  const UsageSummaryItem({required this.usageKey, required this.window});

  @override
  bool operator ==(Object other) =>
      other is UsageSummaryItem &&
      other.usageKey == usageKey &&
      other.window == window;

  @override
  int get hashCode => Object.hash(usageKey, window);

  @override
  String toString() => 'UsageSummaryItem($usageKey, $window)';
}

/// Serializes [items] for SharedPreferences. Usage keys and model labels come
/// from the server and may hold any character, so they are stored as fields.
String usageSummaryItemsToJson(List<UsageSummaryItem> items) => jsonEncode([
  for (final item in items) {'usageKey': item.usageKey, 'window': item.window},
]);

/// Parses a saved selection. Returns null when [raw] is missing or malformed,
/// which means "not customized". An empty list is a valid selection.
List<UsageSummaryItem>? usageSummaryItemsFromJson(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return null;
    final items = <UsageSummaryItem>[];
    for (final entry in decoded) {
      if (entry is! Map) continue;
      final usageKey = entry['usageKey'];
      final window = entry['window'];
      if (usageKey is! String || window is! String) continue;
      if (usageKey.isEmpty || window.isEmpty) continue;
      final item = UsageSummaryItem(usageKey: usageKey, window: window);
      if (!items.contains(item)) items.add(item);
    }
    return List.unmodifiable(items);
  } catch (_) {
    return null;
  }
}

/// Providers in the order their usage is shown: the agents enabled for the new
/// session sheet in their saved order, then every other provider.
List<Provider> usageProviderOrder(
  List<NewSessionTab> newSessionTabs, {
  required bool antigravity,
}) {
  final order = <Provider>[
    for (final tab in enabledAgents(newSessionTabs, antigravity: antigravity))
      tab.toProvider(),
  ];
  for (final provider in Provider.values) {
    if (!order.contains(provider)) order.add(provider);
  }
  return order;
}

/// A window shown in the session list summary.
class UsageSummaryMetric {
  /// Window id (see [UsageSummaryItem.window]).
  final String id;
  final UsageWindow window;

  const UsageSummaryMetric({required this.id, required this.window});

  String get label => usageWindowLabel(id);
}

/// A usage entry and the windows of it shown in the session list summary.
class UsageSummaryEntry {
  final UsageInfo info;
  final List<UsageSummaryMetric> metrics;

  /// Whether the group name is shown next to the provider icon, to tell
  /// several entries of one provider apart.
  final bool showGroupLabel;

  const UsageSummaryEntry({
    required this.info,
    required this.metrics,
    this.showGroupLabel = false,
  });
}

bool _isExhausted(UsageWindow window) => window.utilization >= 100;

UsageWindow? _windowOf(UsageInfo info, String id) {
  if (id == usageWindowFiveHour) return info.fiveHour;
  if (id == usageWindowSevenDay) return info.sevenDay;
  for (final model in info.modelWindows) {
    if (usageModelWindowId(model.label) == id) return model;
  }
  return null;
}

/// Window ids [info] reports, in display order: 5h, 1w, then model windows.
List<String> usageWindowIds(UsageInfo info) => [
  if (info.fiveHour != null) usageWindowFiveHour,
  if (info.sevenDay != null) usageWindowSevenDay,
  for (final model in info.modelWindows) usageModelWindowId(model.label),
];

List<UsageInfo> _orderedEntries(
  List<UsageInfo> providers,
  List<Provider> providerOrder,
  Set<String> hiddenUsageKeys,
) => [
  for (final provider in providerOrder)
    ...providers.where(
      (usage) =>
          usage.provider == provider.value &&
          usage.hasData &&
          !isUsageInfoHidden(usage, hiddenUsageKeys),
    ),
];

/// The selection used until the user customizes it: the 5h window of every
/// entry. Antigravity has several quota groups; only one is picked, the Gemini
/// one (its own models) when present.
List<UsageSummaryItem> defaultUsageSummaryItems(List<UsageInfo> providers) {
  final items = <UsageSummaryItem>[];
  final seenProviders = <String>{};
  for (final usage in providers) {
    if (!usage.hasData) continue;
    if (usage.provider == Provider.antigravity.value) {
      if (!seenProviders.add(usage.provider)) continue;
      final groups = providers
          .where((u) => u.provider == usage.provider && u.hasData)
          .toList();
      final gemini = groups.where(
        (u) => u.label?.toLowerCase().contains('gemini') ?? false,
      );
      final picked = gemini.isEmpty ? groups.first : gemini.first;
      items.add(
        UsageSummaryItem(
          usageKey: picked.usageKey,
          window: usageWindowFiveHour,
        ),
      );
      continue;
    }
    items.add(
      UsageSummaryItem(usageKey: usage.usageKey, window: usageWindowFiveHour),
    );
  }
  return items;
}

/// Resolves what the session list summary shows.
///
/// [items] is the saved selection, or null to use
/// [defaultUsageSummaryItems]. Entries hidden by [hiddenUsageKeys] are left
/// out, and entries follow [providerOrder].
///
/// A selected 5h window the entry does not report is replaced by its 1w
/// window, so an entry with only a weekly limit still shows.
///
/// With [smart], an entry whose weekly quota is exhausted shows only 1w:
/// sessions stop then whatever the other windows say, and showing those would
/// make the stop look unexplained.
List<UsageSummaryEntry> resolveUsageSummary(
  List<UsageInfo> providers, {
  List<UsageSummaryItem>? items,
  bool smart = true,
  Set<String> hiddenUsageKeys = const {},
  List<Provider> providerOrder = Provider.values,
}) {
  final visible = _orderedEntries(providers, providerOrder, hiddenUsageKeys);
  final selection = items ?? defaultUsageSummaryItems(visible);
  final entries = <({UsageInfo info, List<UsageSummaryMetric> metrics})>[];

  for (final info in visible) {
    final selected = {
      for (final item in selection)
        if (item.usageKey == info.usageKey) item.window,
    };
    if (selected.isEmpty) continue;

    final sevenDay = info.sevenDay;
    if (smart && sevenDay != null && _isExhausted(sevenDay)) {
      entries.add((
        info: info,
        metrics: [
          UsageSummaryMetric(id: usageWindowSevenDay, window: sevenDay),
        ],
      ));
      continue;
    }

    if (selected.contains(usageWindowFiveHour) && info.fiveHour == null) {
      selected.add(usageWindowSevenDay);
    }
    final metrics = [
      for (final id in usageWindowIds(info))
        if (selected.contains(id))
          UsageSummaryMetric(id: id, window: _windowOf(info, id)!),
    ];
    if (metrics.isNotEmpty) entries.add((info: info, metrics: metrics));
  }

  final countByProvider = <String, int>{};
  for (final entry in entries) {
    countByProvider.update(
      entry.info.provider,
      (count) => count + 1,
      ifAbsent: () => 1,
    );
  }
  return [
    for (final entry in entries)
      UsageSummaryEntry(
        info: entry.info,
        metrics: entry.metrics,
        showGroupLabel:
            entry.info.compactGroupLabel != null &&
            countByProvider[entry.info.provider]! > 1,
      ),
  ];
}

/// A usage entry and the windows the user can pick for it.
class UsageSummaryOptionGroup {
  final String usageKey;
  final Provider? provider;
  final String label;
  final List<String> windows;

  const UsageSummaryOptionGroup({
    required this.usageKey,
    required this.provider,
    required this.label,
    required this.windows,
  });
}

/// Builds the choices for the summary item sheet: 5h, 1w and every model
/// window the Bridge reports for the entries not hidden by
/// [hiddenUsageKeys], plus saved
/// [selection] items that are not reported now so they can still be removed.
List<UsageSummaryOptionGroup> buildUsageSummaryOptionGroups({
  required List<UsageInfo> providers,
  required List<UsageSummaryItem> selection,
  Set<String> hiddenUsageKeys = const {},
  List<Provider> providerOrder = Provider.values,
}) {
  final windowsByKey = <String, List<String>>{};
  for (final info in _orderedEntries(
    providers,
    providerOrder,
    hiddenUsageKeys,
  )) {
    // 5h and 1w are always offered: a window can be missing for a while (an
    // expired window, a short-term limit switched off), and the choice must
    // not depend on when the sheet is opened.
    final windows = windowsByKey.putIfAbsent(
      info.usageKey,
      () => [usageWindowFiveHour, usageWindowSevenDay],
    );
    for (final id in usageWindowIds(info)) {
      if (!windows.contains(id)) windows.add(id);
    }
  }
  for (final item in selection) {
    final provider = usageKeyProvider(item.usageKey);
    if (hiddenUsageKeys.contains(item.usageKey) ||
        (provider != null && hiddenUsageKeys.contains(provider.value))) {
      continue;
    }
    final windows = windowsByKey.putIfAbsent(item.usageKey, () => []);
    if (!windows.contains(item.window)) windows.add(item.window);
  }

  int providerRank(String usageKey) {
    final provider = usageKeyProvider(usageKey);
    final index = provider == null ? -1 : providerOrder.indexOf(provider);
    return index == -1 ? providerOrder.length : index;
  }

  final keys = windowsByKey.keys.toList();
  final position = {for (final (i, key) in keys.indexed) key: i};
  keys.sort((a, b) {
    final byProvider = providerRank(a).compareTo(providerRank(b));
    return byProvider != 0 ? byProvider : position[a]!.compareTo(position[b]!);
  });

  return [
    for (final key in keys)
      UsageSummaryOptionGroup(
        usageKey: key,
        provider: usageKeyProvider(key),
        label: usageKeyDisplayLabel(key),
        windows: _sortedWindows(windowsByKey[key]!),
      ),
  ];
}

List<String> _sortedWindows(List<String> windows) {
  int rank(String id) => switch (id) {
    usageWindowFiveHour => 0,
    usageWindowSevenDay => 1,
    _ => 2,
  };
  final position = {for (final (i, id) in windows.indexed) id: i};
  return [...windows]..sort((a, b) {
    final byRank = rank(a).compareTo(rank(b));
    return byRank != 0 ? byRank : position[a]!.compareTo(position[b]!);
  });
}
