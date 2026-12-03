import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/usage_visibility.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/provider_style.dart';
import '../../../widgets/workspace_pane_chrome.dart';

/// Shows a bottom sheet to choose which usage tools and quota groups appear in
/// both the session list header and the settings usage card.
Future<void> showUsageVisibilityBottomSheet({
  required BuildContext context,
  required List<UsageVisibilityItem> items,
  required Set<String> initialHiddenKeys,
  required ValueChanged<Set<String>> onSaved,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    constraints: macOSModalBottomSheetConstraints(context),
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => _UsageVisibilityBottomSheetContent(
      items: items,
      initialHiddenKeys: initialHiddenKeys,
      onSaved: (updatedHidden) {
        onSaved(updatedHidden);
        Navigator.pop(ctx);
      },
    ),
  );
}

class _UsageVisibilityBottomSheetContent extends StatefulWidget {
  final List<UsageVisibilityItem> items;
  final Set<String> initialHiddenKeys;
  final ValueChanged<Set<String>> onSaved;

  const _UsageVisibilityBottomSheetContent({
    required this.items,
    required this.initialHiddenKeys,
    required this.onSaved,
  });

  @override
  State<_UsageVisibilityBottomSheetContent> createState() =>
      _UsageVisibilityBottomSheetContentState();
}

class _UsageVisibilityBottomSheetContentState
    extends State<_UsageVisibilityBottomSheetContent> {
  late Set<String> _visibleKeys;

  @override
  void initState() {
    super.initState();
    _visibleKeys = {
      for (final item in widget.items)
        if (!isUsageKeyHidden(
          item.key,
          item.provider,
          widget.initialHiddenKeys,
        ))
          item.key,
    };
  }

  void _toggleItem(String key, bool visible) {
    HapticFeedback.selectionClick();
    setState(() {
      if (visible) {
        _visibleKeys.add(key);
      } else {
        _visibleKeys.remove(key);
      }
    });
  }

  void _save() {
    widget.onSaved(
      computeUpdatedHiddenUsageKeys(
        items: widget.items,
        visibleKeys: _visibleKeys,
        previousHiddenKeys: widget.initialHiddenKeys,
      ),
    );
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
        maxHeight: MediaQuery.sizeOf(context).height * 0.82,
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
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
            child: Row(
              children: [
                Icon(Icons.tune_rounded, color: cs.primary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l.usageVisibilityTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l.usageVisibilityDescription,
                style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
              ),
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: ListView.builder(
              key: const ValueKey('usage_visibility_list'),
              shrinkWrap: true,
              itemCount: widget.items.length,
              itemBuilder: (context, index) {
                final item = widget.items[index];
                final visible = _visibleKeys.contains(item.key);
                return _UsageVisibilityRow(
                  item: item,
                  visible: visible,
                  onChanged: (value) => _toggleItem(item.key, value),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const ValueKey('usage_visibility_save_button'),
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

class _UsageVisibilityRow extends StatelessWidget {
  final UsageVisibilityItem item;
  final bool visible;
  final ValueChanged<bool> onChanged;

  const _UsageVisibilityRow({
    required this.item,
    required this.visible,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final provider = item.provider;
    final leading = provider != null
        ? ProviderIcon(
            provider,
            size: 20,
            color: providerStyleFor(context, provider).foreground,
          )
        : Icon(Icons.code, size: 20, color: cs.primary);

    return SwitchListTile.adaptive(
      key: ValueKey('usage_visibility_toggle_${item.key}'),
      secondary: leading,
      title: Text(item.label),
      value: visible,
      onChanged: onChanged,
    );
  }
}
