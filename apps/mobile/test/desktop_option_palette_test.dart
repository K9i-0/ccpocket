import 'package:ccpocket/l10n/app_localizations.dart';
import 'package:ccpocket/l10n/app_localizations_delegates.dart';
import 'package:ccpocket/theme/app_theme.dart';
import 'package:ccpocket/widgets/desktop_option_palette.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _options = [
  PaletteOption(value: 'a', label: 'Alpha', key: ValueKey('option_a')),
  PaletteOption(value: 'b', label: 'Beta', key: ValueKey('option_b')),
  PaletteOption(value: 'c', label: 'Gamma', key: ValueKey('option_c')),
];

void main() {
  late List<String?> results;
  late TextEditingController composer;
  late FocusNode composerFocus;

  setUp(() {
    results = [];
    composer = TextEditingController();
    composerFocus = FocusNode();
  });

  tearDown(() {
    composer.dispose();
    composerFocus.dispose();
  });

  /// A text field standing in for the composer, and a button that opens the
  /// palette the way a shortcut does: without taking the focus itself.
  Future<void> pumpHost(WidgetTester tester, {String? current = 'b'}) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                TextField(controller: composer, focusNode: composerFocus),
                GestureDetector(
                  key: const ValueKey('open'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () async {
                    results.add(
                      await showDesktopOptionPalette<String>(
                        context: context,
                        title: 'Pick',
                        options: _options,
                        current: current,
                      ),
                    );
                  },
                  child: const SizedBox(width: 40, height: 40),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    composerFocus.requestFocus();
    await tester.pump();
  }

  // Not pumpAndSettle: the focused text field's cursor never stops animating.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('open')));
    await settle(tester);
  }

  bool isSelected(WidgetTester tester, String key) =>
      tester.widget<ListTile>(find.byKey(ValueKey(key))).selected;

  testWidgets('a number key picks that option at once', (tester) async {
    await pumpHost(tester);
    await open(tester);
    expect(find.byKey(const ValueKey('desktop_palette')), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
    await settle(tester);

    expect(results, ['c']);
    expect(find.byKey(const ValueKey('desktop_palette')), findsNothing);
    // The digit went to the palette, and the composer is ready to type again.
    expect(composer.text, isEmpty);
    expect(composerFocus.hasPrimaryFocus, isTrue);
  });

  testWidgets('the numpad picks too, and a number past the list does nothing', (
    tester,
  ) async {
    await pumpHost(tester);
    await open(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.digit4);
    await settle(tester);
    expect(find.byKey(const ValueKey('desktop_palette')), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.numpad1);
    await settle(tester);
    expect(results, ['a']);
  });

  testWidgets('a number with a modifier held is not a pick', (tester) async {
    await pumpHost(tester);
    await open(tester);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await settle(tester);

    expect(results, isEmpty);
    expect(find.byKey(const ValueKey('desktop_palette')), findsOneWidget);
  });

  testWidgets('starts on the current option; arrows wrap and Enter picks', (
    tester,
  ) async {
    await pumpHost(tester);
    await open(tester);
    expect(isSelected(tester, 'option_b'), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(isSelected(tester, 'option_c'), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(isSelected(tester, 'option_a'), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(isSelected(tester, 'option_c'), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(results, ['c']);
  });

  testWidgets('Ctrl+N and Ctrl+P move the selection', (tester) async {
    await pumpHost(tester, current: 'a');
    await open(tester);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyP);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();

    expect(isSelected(tester, 'option_b'), isTrue);
  });

  testWidgets('Escape closes without a pick', (tester) async {
    await pumpHost(tester);
    await open(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);

    expect(results, [null]);
    expect(find.byKey(const ValueKey('desktop_palette')), findsNothing);
    expect(composerFocus.hasPrimaryFocus, isTrue);
  });

  testWidgets('a click picks the option', (tester) async {
    await pumpHost(tester);
    await open(tester);

    await tester.tap(find.byKey(const ValueKey('option_a')));
    await settle(tester);

    expect(results, ['a']);
  });

  testWidgets('asking for a palette while one is open closes it', (
    tester,
  ) async {
    await pumpHost(tester);
    await open(tester);
    final context = tester.element(find.byKey(const ValueKey('open')));

    // The shortcut again: it arrives from the menu bar whatever has focus.
    final second = showDesktopOptionPalette<String>(
      context: context,
      title: 'Pick',
      options: _options,
    );
    await settle(tester);

    expect(await second, isNull);
    expect(results, [null]);
    expect(find.byKey(const ValueKey('desktop_palette')), findsNothing);

    // And it opens again afterwards.
    await open(tester);
    expect(find.byKey(const ValueKey('desktop_palette')), findsOneWidget);
  });
}
