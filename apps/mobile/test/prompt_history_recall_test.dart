import 'package:ccpocket/features/prompt_history/prompt_history_recall.dart';
import 'package:ccpocket/features/settings/sections/shortcuts_settings_section.dart';
import 'package:ccpocket/services/prompt_history_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PromptHistoryRecall', () {
    late int loads;
    late List<String> history;
    late PromptHistoryRecall recall;

    setUp(() {
      loads = 0;
      history = ['newest', 'middle', 'oldest'];
      recall = PromptHistoryRecall(
        loadEntries: () async {
          loads += 1;
          return history;
        },
      );
    });

    test('steps back from an empty composer and stops at the oldest', () async {
      expect(await recall.step('', older: true), 'newest');
      expect(await recall.step('newest', older: true), 'middle');
      expect(await recall.step('middle', older: true), 'oldest');
      expect(await recall.step('oldest', older: true), isNull);
      expect(loads, 1);
    });

    test('steps forward again and ends on the empty composer', () async {
      await recall.step('', older: true);
      await recall.step('newest', older: true);
      expect(await recall.step('middle', older: false), 'newest');
      expect(await recall.step('newest', older: false), '');
      expect(recall.isBrowsing(''), isFalse);
      expect(recall.canStep('', older: false), isFalse);
    });

    test('leaves a draft alone', () async {
      expect(recall.canStep('half written', older: true), isFalse);
      expect(await recall.step('half written', older: true), isNull);
      expect(loads, 0);
    });

    test('does not start with the newer key', () async {
      expect(recall.canStep('', older: false), isFalse);
      expect(await recall.step('', older: false), isNull);
    });

    test('editing a recalled prompt ends the stepping', () async {
      await recall.step('', older: true);
      expect(recall.canStep('newest!', older: true), isFalse);
      expect(recall.canStep('newest!', older: false), isFalse);
    });

    test('reloads the history each time stepping starts', () async {
      await recall.step('', older: true);
      history = ['just sent', ...history];
      // The prompt was sent, so the composer is empty again.
      expect(await recall.step('', older: true), 'just sent');
      expect(loads, 2);
    });

    test('ignores keys while the history is loading', () async {
      final first = recall.step('', older: true);
      expect(await recall.step('', older: true), isNull);
      expect(await first, 'newest');
    });

    test('does nothing without history', () async {
      history = [];
      expect(await recall.step('', older: true), isNull);
    });
  });

  group('PromptHistoryService.matchesQuery', () {
    test('matches every word in any order, ignoring case', () {
      expect(
        PromptHistoryService.matchesQuery('Fix the Login bug', 'login FIX'),
        isTrue,
      );
      expect(
        PromptHistoryService.matchesQuery('Fix the login bug', 'fix logout'),
        isFalse,
      );
    });

    test('an empty query matches everything', () {
      expect(PromptHistoryService.matchesQuery('anything', ''), isTrue);
      expect(PromptHistoryService.matchesQuery('anything', '   '), isTrue);
    });

    test('matches Japanese text', () {
      expect(
        PromptHistoryService.matchesQuery('ログインの不具合を直して', '不具合 ログイン'),
        isTrue,
      );
    });
  });

  group('DesktopShortcutCatalog.keysLabel', () {
    test('joins the keys the way each platform writes them', () {
      expect(
        DesktopShortcutCatalog.keysLabel(
          'prompt_history',
          isMacOS: true,
          isDesktop: true,
        ),
        '⇧⌘H',
      );
      expect(
        DesktopShortcutCatalog.keysLabel(
          'prompt_history',
          isMacOS: false,
          isDesktop: true,
        ),
        'Ctrl+Shift+H',
      );
    });

    test('is absent on phones, for unknown ids and for macOS-only keys', () {
      expect(
        DesktopShortcutCatalog.keysLabel('prompt_history', isDesktop: false),
        isNull,
      );
      expect(
        DesktopShortcutCatalog.keysLabel('no_such_shortcut', isDesktop: true),
        isNull,
      );
      expect(
        DesktopShortcutCatalog.keysLabel(
          'open_local_bridge',
          isMacOS: false,
          isDesktop: true,
        ),
        isNull,
      );
    });
  });
}
