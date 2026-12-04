import 'package:flutter/services.dart';

/// Whether [event] is a press of [key] with no modifier held.
bool isPlainKeyPress(KeyEvent event, LogicalKeyboardKey key) {
  if (event is! KeyDownEvent && event is! KeyRepeatEvent) return false;
  if (event.logicalKey != key) return false;
  final hardware = HardwareKeyboard.instance;
  return !hardware.isShiftPressed &&
      !hardware.isMetaPressed &&
      !hardware.isAltPressed &&
      !hardware.isControlPressed;
}

/// Whether [event] is Ctrl+[key], e.g. Ctrl+P.
///
/// macOS can deliver Ctrl+letter text-editing bindings without the control
/// modifier set, so a press that carries the control character, or no
/// character at all, also counts. A typed letter always carries its
/// character. The composer's Ctrl+K / Ctrl+D handling works the same way.
bool isControlLetterPress(
  KeyEvent event, {
  required LogicalKeyboardKey key,
  required int controlCharacter,
}) {
  if (event is! KeyDownEvent && event is! KeyRepeatEvent) return false;
  if (event.logicalKey != key) return false;
  final hardware = HardwareKeyboard.instance;
  if (hardware.isMetaPressed ||
      hardware.isAltPressed ||
      hardware.isShiftPressed) {
    return false;
  }
  if (hardware.isControlPressed) return true;
  final character = event.character;
  if (character == null) return true;
  final runes = character.runes.toList(growable: false);
  return runes.length == 1 && runes.single == controlCharacter;
}

/// ↑ or Ctrl+P: the previous item of a list, or an older prompt.
bool isPreviousItemKey(KeyEvent event) =>
    isPlainKeyPress(event, LogicalKeyboardKey.arrowUp) ||
    isControlLetterPress(
      event,
      key: LogicalKeyboardKey.keyP,
      controlCharacter: 0x10,
    );

/// ↓ or Ctrl+N: the next item of a list, or a newer prompt.
bool isNextItemKey(KeyEvent event) =>
    isPlainKeyPress(event, LogicalKeyboardKey.arrowDown) ||
    isControlLetterPress(
      event,
      key: LogicalKeyboardKey.keyN,
      controlCharacter: 0x0e,
    );
