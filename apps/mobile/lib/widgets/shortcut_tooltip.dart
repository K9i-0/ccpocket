import 'package:material_ui/material_ui.dart';

import '../features/settings/sections/shortcuts_settings_section.dart';

/// A tooltip that shows a control's keyboard shortcut after its label, dimmed
/// like the key equivalents in a macOS menu.
///
/// [shortcutId] names an entry of [DesktopShortcutCatalog]. On phones and
/// tablets, or without an id, only [message] is shown.
class ShortcutTooltip extends StatelessWidget {
  const ShortcutTooltip({
    super.key,
    required this.message,
    required this.child,
    this.shortcutId,
  });

  final String message;
  final String? shortcutId;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final id = shortcutId;
    final keys = id == null ? null : DesktopShortcutCatalog.keysLabel(id);
    if (keys == null) return Tooltip(message: message, child: child);
    final color = TooltipTheme.of(context).textStyle?.color ?? Colors.white;
    return Tooltip(
      richMessage: TextSpan(
        text: message,
        children: [
          TextSpan(
            text: ' $keys',
            style: TextStyle(color: color.withValues(alpha: 0.55)),
          ),
        ],
      ),
      child: child,
    );
  }
}
