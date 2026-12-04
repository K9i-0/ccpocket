import 'dart:async';

import 'package:ccpocket/features/session_list/widgets/machine_quick_connect_sheet.dart';
import 'package:ccpocket/l10n/app_localizations.dart';
import 'package:ccpocket/l10n/app_localizations_delegates.dart';
import 'package:ccpocket/theme/app_theme.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _secret = 'sk-very-secret-key';
const _link =
    'ccpocket://connect?url=ws%3A%2F%2F192.168.1.5%3A8765&token=$_secret';

void main() {
  late List<String> checked;
  late List<(String, String?)> connected;
  late bool advancedOpened;

  setUp(() {
    checked = [];
    connected = [];
    advancedOpened = false;
  });

  Future<void> openSheet(
    WidgetTester tester, {
    QuickConnectCheck check = const QuickConnectCheck(reachable: true),
    Future<QuickConnectCheck> Function(String target)? onCheck,
    String? clipboard,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => MachineQuickConnectSheet(
                  readClipboard: () async => clipboard,
                  onCheck:
                      onCheck ??
                      (target) async {
                        checked.add(target);
                        return check;
                      },
                  onConnect: (target, apiKey) =>
                      connected.add((target, apiKey)),
                  onOpenAdvanced: () => advancedOpened = true,
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  final sheet = find.byKey(const ValueKey('quick_connect_sheet'));
  final input = find.byKey(const ValueKey('quick_connect_input'));
  final submit = find.byKey(const ValueKey('quick_connect_submit_button'));
  final paste = find.byKey(const ValueKey('quick_connect_paste_button'));
  final keyInput = find.byKey(const ValueKey('quick_connect_api_key_input'));
  final summary = find.byKey(const ValueKey('quick_connect_hidden_summary'));
  final error = find.byKey(const ValueKey('quick_connect_error'));

  testWidgets('typed address connects without asking for a name or key', (
    tester,
  ) async {
    await openSheet(tester);
    expect(keyInput, findsNothing);

    await tester.enterText(input, 'studio.local');
    await tester.testTextInput.receiveAction(TextInputAction.go);
    await tester.pumpAndSettle();

    expect(checked, ['studio.local']);
    expect(connected, [('studio.local', null)]);
    expect(sheet, findsNothing);
  });

  testWidgets('pasting a link with a key into the field hides it', (
    tester,
  ) async {
    await openSheet(tester);
    await tester.enterText(input, _link);
    await tester.pumpAndSettle();

    expect(summary, findsOneWidget);
    expect(input, findsNothing);
    expect(find.text('192.168.1.5:8765'), findsOneWidget);
    expect(find.textContaining(_secret), findsNothing);
    expect(connected, isEmpty);

    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(connected, [('ws://192.168.1.5:8765', _secret)]);
  });

  testWidgets('a link pasted over longer text is hidden', (tester) async {
    await openSheet(tester);
    await tester.enterText(input, 'x' * 200);
    await tester.enterText(input, _link);
    await tester.pumpAndSettle();

    expect(summary, findsOneWidget);
    expect(find.textContaining(_secret), findsNothing);
  });

  testWidgets('Enter connects after a pasted link replaced the field', (
    tester,
  ) async {
    await openSheet(tester);
    await tester.enterText(input, _link);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(connected, [('ws://192.168.1.5:8765', _secret)]);
  });

  testWidgets('a ws URL with a token query is hidden too', (tester) async {
    await openSheet(tester);
    await tester.enterText(input, 'ws://10.0.0.2:8765?token=$_secret');
    await tester.pumpAndSettle();

    expect(summary, findsOneWidget);
    expect(find.textContaining(_secret), findsNothing);
  });

  testWidgets('clearing a hidden link brings the empty field back', (
    tester,
  ) async {
    await openSheet(tester);
    await tester.enterText(input, _link);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('quick_connect_clear_button')));
    await tester.pumpAndSettle();

    expect(summary, findsNothing);
    expect(tester.widget<TextField>(input).controller!.text, isEmpty);
    expect(find.textContaining(_secret), findsNothing);
  });

  testWidgets('paste button connects right away and never shows the key', (
    tester,
  ) async {
    final gate = Completer<QuickConnectCheck>();
    await openSheet(tester, clipboard: _link, onCheck: (_) => gate.future);
    await tester.tap(paste);
    await tester.pump();

    // Still checking: the summary is on screen, the key is not.
    expect(summary, findsOneWidget);
    expect(find.textContaining(_secret), findsNothing);
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);

    gate.complete(const QuickConnectCheck(reachable: true, authRequired: true));
    await tester.pumpAndSettle();
    expect(connected, [('ws://192.168.1.5:8765', _secret)]);
    expect(sheet, findsNothing);
  });

  testWidgets('paste button rejects other clipboard text without showing it', (
    tester,
  ) async {
    await openSheet(tester, clipboard: 'my password is hunter2');
    await tester.tap(paste);
    await tester.pumpAndSettle();

    expect(error, findsOneWidget);
    expect(find.textContaining('hunter2'), findsNothing);
    expect(tester.widget<TextField>(input).controller!.text, isEmpty);
    expect(checked, isEmpty);
  });

  testWidgets('empty clipboard shows guidance', (tester) async {
    await openSheet(tester);
    await tester.tap(paste);
    await tester.pumpAndSettle();
    expect(error, findsOneWidget);
    expect(connected, isEmpty);
  });

  testWidgets('asks for the API key only when the Bridge requires one', (
    tester,
  ) async {
    await openSheet(
      tester,
      check: const QuickConnectCheck(reachable: true, authRequired: true),
    );
    await tester.enterText(input, '10.0.0.2:8765');
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(connected, isEmpty);
    expect(keyInput, findsOneWidget);
    expect(tester.widget<TextField>(keyInput).obscureText, isTrue);

    await tester.enterText(keyInput, ' $_secret ');
    await tester.testTextInput.receiveAction(TextInputAction.go);
    await tester.pumpAndSettle();
    expect(connected, [('10.0.0.2:8765', _secret)]);
  });

  testWidgets('unreachable target stays open with an error', (tester) async {
    await openSheet(tester, check: const QuickConnectCheck(reachable: false));
    await tester.enterText(input, _link);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(sheet, findsOneWidget);
    expect(find.textContaining('192.168.1.5:8765'), findsWidgets);
    expect(find.textContaining(_secret), findsNothing);
    expect(connected, isEmpty);
  });

  testWidgets('unrecognized input is rejected before any request', (
    tester,
  ) async {
    await openSheet(tester);
    await tester.enterText(input, 'not a target');
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(error, findsOneWidget);
    expect(checked, isEmpty);
  });

  testWidgets('closing while checking does not connect', (tester) async {
    final gate = Completer<QuickConnectCheck>();
    await openSheet(tester, onCheck: (_) => gate.future);
    await tester.enterText(input, 'studio.local');
    await tester.tap(submit);
    await tester.pump();
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    gate.complete(const QuickConnectCheck(reachable: true));
    await tester.pumpAndSettle();
    expect(connected, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('advanced link closes the sheet and opens the full form', (
    tester,
  ) async {
    await openSheet(tester);
    await tester.tap(
      find.byKey(const ValueKey('quick_connect_advanced_button')),
    );
    await tester.pumpAndSettle();

    expect(sheet, findsNothing);
    expect(advancedOpened, isTrue);
  });
}
