import 'messages.dart';

/// A single toggleable row in the usage visibility bottom sheet.
class UsageVisibilityItem {
  final String key;
  final Provider? provider;
  final String label;

  const UsageVisibilityItem({
    required this.key,
    required this.provider,
    required this.label,
  });
}

/// Returns whether a [UsageInfo] entry is hidden by [hiddenUsageKeys].
///
/// Matches either the entry's exact [UsageInfo.usageKey] (e.g.
/// `antigravity:Claude and GPT models`) or its provider-wide key (e.g.
/// `antigravity`, `codex`).
bool isUsageInfoHidden(UsageInfo info, Set<String> hiddenUsageKeys) {
  return hiddenUsageKeys.contains(info.usageKey) ||
      hiddenUsageKeys.contains(info.provider);
}

/// Returns whether a visibility sheet item with [key] and [provider] is hidden.
bool isUsageKeyHidden(
  String key,
  Provider? provider,
  Set<String> hiddenUsageKeys,
) {
  if (hiddenUsageKeys.contains(key)) return true;
  if (provider != null && hiddenUsageKeys.contains(provider.value)) return true;
  return false;
}

/// Returns [providers] ordered by [providerOrder], excluding entries hidden
/// by [hiddenUsageKeys].
List<UsageInfo> visibleUsageInfos(
  List<UsageInfo> providers, {
  Set<String> hiddenUsageKeys = const {},
  bool includeErrors = false,
  List<Provider> providerOrder = Provider.values,
}) {
  return [
    for (final provider in providerOrder)
      ...providers.where(
        (info) =>
            info.provider == provider.value &&
            (info.hasData || (includeErrors && info.hasError)) &&
            !isUsageInfoHidden(info, hiddenUsageKeys),
      ),
  ];
}

/// Builds a human-readable label for a persisted usage key.
String usageKeyDisplayLabel(String usageKey) {
  final colonIndex = usageKey.indexOf(':');
  final providerRaw = colonIndex == -1
      ? usageKey
      : usageKey.substring(0, colonIndex);
  final groupRaw = colonIndex == -1 ? null : usageKey.substring(colonIndex + 1);
  final provider = Provider.fromValue(providerRaw);
  final providerName = provider?.label ?? providerRaw;
  final groupLabel = UsageInfo(
    provider: providerRaw,
    label: groupRaw,
  ).groupLabel;
  return groupLabel == null ? providerName : '$providerName · $groupLabel';
}

/// Extracts the [Provider] from a usage key, if known.
Provider? usageKeyProvider(String usageKey) {
  final colonIndex = usageKey.indexOf(':');
  final providerRaw = colonIndex == -1
      ? usageKey
      : usageKey.substring(0, colonIndex);
  return Provider.fromValue(providerRaw);
}

/// Builds the list of toggleable usage entries from the latest Bridge usage
/// snapshot, Antigravity catalog availability, and any persisted hidden keys.
List<UsageVisibilityItem> buildUsageVisibilityItems({
  required List<UsageInfo> providers,
  required Set<String> hiddenUsageKeys,
  required bool hasAntigravityCatalog,
}) {
  final items = <UsageVisibilityItem>[];
  final seen = <String>{};
  var hasAntigravityEntries = false;
  final groupedProviders = <String>{};

  for (final provider in Provider.values) {
    final entries = providers.where(
      (info) =>
          info.provider == provider.value && (info.hasData || info.hasError),
    );
    for (final info in entries) {
      if (provider == Provider.antigravity) {
        hasAntigravityEntries = true;
      }
      if (info.label != null) {
        groupedProviders.add(info.provider);
      }
      if (!seen.add(info.usageKey)) continue;
      items.add(
        UsageVisibilityItem(
          key: info.usageKey,
          provider: provider,
          label: usageKeyDisplayLabel(info.usageKey),
        ),
      );
    }
  }

  // When Antigravity is available on the Bridge without usage rows yet (e.g.
  // before a manual refresh or under API-key auth), let the user hide its hint.
  if (!hasAntigravityEntries &&
      hasAntigravityCatalog &&
      seen.add(Provider.antigravity.value)) {
    items.add(
      UsageVisibilityItem(
        key: Provider.antigravity.value,
        provider: Provider.antigravity,
        label: Provider.antigravity.label,
      ),
    );
  }

  // Include persisted hidden keys that are not currently reported so the user
  // can always re-enable them.
  final sortedHidden = hiddenUsageKeys.toList()..sort();
  for (final key in sortedHidden) {
    if (seen.contains(key)) continue;
    // Skip a provider-wide key when its individual quota groups are shown.
    if (!key.contains(':') && groupedProviders.contains(key)) continue;
    seen.add(key);
    items.add(
      UsageVisibilityItem(
        key: key,
        provider: usageKeyProvider(key),
        label: usageKeyDisplayLabel(key),
      ),
    );
  }

  return items;
}

/// Computes the next persisted [hiddenUsageKeys] set after the user edits the
/// visibility sheet.
Set<String> computeUpdatedHiddenUsageKeys({
  required List<UsageVisibilityItem> items,
  required Set<String> visibleKeys,
  required Set<String> previousHiddenKeys,
}) {
  final next = Set<String>.from(previousHiddenKeys);
  final groupedProviders = <String>{};
  for (final item in items) {
    next.remove(item.key);
    if (item.key.contains(':') && item.provider != null) {
      groupedProviders.add(item.provider!.value);
    }
  }
  // Replace a provider-wide hide key with explicit per-group keys when those
  // groups are present in the sheet.
  next.removeAll(groupedProviders);

  for (final item in items) {
    if (!visibleKeys.contains(item.key)) {
      next.add(item.key);
    }
  }
  return Set<String>.unmodifiable(next);
}
