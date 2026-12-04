/// Steps through earlier prompts from the composer, like a shell's ↑ / ↓.
///
/// Stepping starts only from an empty composer, so a draft is never replaced.
/// It continues while the composer still holds the prompt that was recalled,
/// and ends as soon as that text is edited.
class PromptHistoryRecall {
  PromptHistoryRecall({required this.loadEntries});

  /// Loads the prompts to step through, newest first.
  final Future<List<String>> Function() loadEntries;

  List<String> _entries = const [];
  int _index = -1;
  String? _recalledText;
  bool _loading = false;

  /// Whether [currentText] is a recalled prompt that has not been edited.
  bool isBrowsing(String currentText) =>
      _recalledText != null && _recalledText == currentText;

  /// Whether a step key belongs to history rather than to caret movement.
  bool canStep(String currentText, {required bool older}) =>
      isBrowsing(currentText) || (older && currentText.isEmpty);

  /// Returns the text the composer should show after one step, or null when
  /// nothing changes (no history, already at the oldest prompt).
  ///
  /// Stepping past the newest prompt returns the empty composer.
  Future<String?> step(String currentText, {required bool older}) async {
    if (_loading || !canStep(currentText, older: older)) return null;
    if (!isBrowsing(currentText)) {
      _loading = true;
      try {
        _entries = await loadEntries();
      } finally {
        _loading = false;
      }
      _index = -1;
    }
    final next = older ? _index + 1 : _index - 1;
    if (next >= _entries.length) return null;
    if (next < 0) {
      _index = -1;
      _recalledText = null;
      return '';
    }
    _index = next;
    return _recalledText = _entries[next];
  }
}
