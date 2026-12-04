import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../utils/keyboard_shortcut_matchers.dart';
import 'desktop_palette.dart';

/// One choice of [showDesktopOptionPalette].
class PaletteOption<T> {
  const PaletteOption({
    required this.value,
    required this.label,
    this.key,
    this.icon,
    this.description,
    this.color,
  });

  final T value;
  final String label;

  /// Key of the option's row, for tests.
  final Key? key;
  final IconData? icon;
  final String? description;

  /// Accent of the option while it is the current one. Defaults to primary.
  final Color? color;
}

BuildContext? _openOptionPalette;

/// Shows a short list of [options] in a desktop palette and returns the one
/// picked, or null when the palette is closed without a choice.
///
/// Driven by the keyboard: a number key picks that option at once, ↑↓ or
/// Ctrl+P/N move the selection and Enter picks it. Calling this while an
/// option palette is open closes that one instead, so the shortcut that opens
/// a palette also closes it.
Future<T?> showDesktopOptionPalette<T>({
  required BuildContext context,
  required String title,
  required List<PaletteOption<T>> options,
  T? current,
}) {
  final open = _openOptionPalette;
  if (open != null) {
    if (open.mounted && (ModalRoute.of(open)?.isCurrent ?? false)) {
      Navigator.of(open).pop();
    }
    return Future.value();
  }
  return showDesktopPalette<T>(
    context: context,
    maxWidth: 440,
    builder: (_) =>
        _OptionPaletteBody<T>(title: title, options: options, current: current),
  );
}

class _OptionPaletteBody<T> extends StatefulWidget {
  const _OptionPaletteBody({
    required this.title,
    required this.options,
    required this.current,
  });

  final String title;
  final List<PaletteOption<T>> options;
  final T? current;

  @override
  State<_OptionPaletteBody<T>> createState() => _OptionPaletteBodyState<T>();
}

class _OptionPaletteBodyState<T> extends State<_OptionPaletteBody<T>> {
  static const _digitKeys = [
    [LogicalKeyboardKey.digit1, LogicalKeyboardKey.numpad1],
    [LogicalKeyboardKey.digit2, LogicalKeyboardKey.numpad2],
    [LogicalKeyboardKey.digit3, LogicalKeyboardKey.numpad3],
    [LogicalKeyboardKey.digit4, LogicalKeyboardKey.numpad4],
    [LogicalKeyboardKey.digit5, LogicalKeyboardKey.numpad5],
    [LogicalKeyboardKey.digit6, LogicalKeyboardKey.numpad6],
    [LogicalKeyboardKey.digit7, LogicalKeyboardKey.numpad7],
    [LogicalKeyboardKey.digit8, LogicalKeyboardKey.numpad8],
    [LogicalKeyboardKey.digit9, LogicalKeyboardKey.numpad9],
  ];

  late final FocusNode _focusNode = FocusNode(
    debugLabel: 'option_palette',
    onKeyEvent: _handleKeyEvent,
  );
  late int _selectedIndex = _initialIndex();

  int _initialIndex() {
    final index = widget.options.indexWhere((o) => o.value == widget.current);
    return index < 0 ? 0 : index;
  }

  @override
  void initState() {
    super.initState();
    _openOptionPalette = context;
  }

  @override
  void dispose() {
    // Cleared here rather than when the route's future completes: a palette
    // whose navigator goes away never completes it.
    if (_openOptionPalette == context) _openOptionPalette = null;
    _focusNode.dispose();
    super.dispose();
  }

  void _pick(int index) =>
      Navigator.of(context).pop(widget.options[index].value);

  void _move(int delta) {
    final count = widget.options.length;
    if (count == 0) return;
    setState(() => _selectedIndex = (_selectedIndex + delta) % count);
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (isNextItemKey(event)) {
      _move(1);
      return KeyEventResult.handled;
    }
    if (isPreviousItemKey(event)) {
      _move(-1);
      return KeyEventResult.handled;
    }
    // Picking closes the palette, so a held key must not pick twice.
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (isPlainKeyPress(event, LogicalKeyboardKey.enter) ||
        isPlainKeyPress(event, LogicalKeyboardKey.numpadEnter)) {
      if (widget.options.isEmpty) return KeyEventResult.ignored;
      _pick(_selectedIndex);
      return KeyEventResult.handled;
    }
    for (var i = 0; i < widget.options.length && i < _digitKeys.length; i++) {
      if (_digitKeys[i].any((key) => isPlainKeyPress(event, key))) {
        _pick(i);
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Text(
              widget.title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: cs.onSurfaceVariant,
              ),
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < widget.options.length; i++)
                    _OptionRow<T>(
                      option: widget.options[i],
                      number: i < _digitKeys.length ? i + 1 : null,
                      selected: i == _selectedIndex,
                      current: widget.options[i].value == widget.current,
                      onTap: () => _pick(i),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            key: const ValueKey('option_palette_keyboard_hint'),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Text(
              l.optionPaletteKeyboardHint,
              style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionRow<T> extends StatelessWidget {
  const _OptionRow({
    required this.option,
    required this.number,
    required this.selected,
    required this.current,
    required this.onTap,
  });

  final PaletteOption<T> option;
  final int? number;
  final bool selected;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final accent = option.color ?? cs.primary;
    final description = option.description;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ListTile(
        key: option.key,
        dense: true,
        selected: selected,
        selectedColor: cs.onSurface,
        selectedTileColor: cs.onSurface.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        leading: option.icon == null
            ? null
            : Icon(option.icon, color: current ? accent : cs.onSurfaceVariant),
        title: Text(option.label),
        subtitle: description == null
            ? null
            : Text(
                description,
                style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
              ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (current) Icon(Icons.check, color: accent, size: 18),
            if (number != null) ...[
              const SizedBox(width: 10),
              Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: cs.outlineVariant),
                ),
                child: Text(
                  '$number',
                  style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                ),
              ),
            ],
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
