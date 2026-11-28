import 'package:ccpocket/features/session_list/services/clipboard_connect_helper.dart';
import 'package:ccpocket/features/session_list/widgets/connect_form.dart';
import 'package:ccpocket/l10n/app_localizations.dart';
import 'package:ccpocket/l10n/app_localizations_delegates.dart';
import 'package:ccpocket/services/connect_deep_link_scope.dart';
import 'package:ccpocket/services/connection_url_parser.dart';
import 'package:ccpocket/theme/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('readConnectionParamsFromClipboard', () {
    test('parses ccpocket://connect deep link with token', () async {
      final result = await readConnectionParamsFromClipboard(
        readClipboard: () async =>
            'ccpocket://connect?url=ws://100.64.0.1:8765&token=secret123',
      );

      expect(result, isA<ClipboardConnectSuccess>());
      final params = (result as ClipboardConnectSuccess).params;
      expect(params.serverUrl, 'ws://100.64.0.1:8765');
      expect(params.token, 'secret123');
    });

    test('parses direct wss:// URL', () async {
      final result = await readConnectionParamsFromClipboard(
        readClipboard: () async => '  wss://bridge.example.com:8765  ',
      );

      expect(result, isA<ClipboardConnectSuccess>());
      final params = (result as ClipboardConnectSuccess).params;
      expect(params.serverUrl, 'wss://bridge.example.com:8765');
      expect(params.token, isNull);
    });

    test('parses bare host:port', () async {
      final result = await readConnectionParamsFromClipboard(
        readClipboard: () async => '192.168.1.50:8765',
      );

      expect(result, isA<ClipboardConnectSuccess>());
      final params = (result as ClipboardConnectSuccess).params;
      expect(params.serverUrl, 'ws://192.168.1.50:8765');
    });

    test(
      'returns empty for null, empty, whitespace, or reader error',
      () async {
        expect(
          await readConnectionParamsFromClipboard(
            readClipboard: () async => null,
          ),
          isA<ClipboardConnectEmpty>(),
        );
        expect(
          await readConnectionParamsFromClipboard(
            readClipboard: () async => '   ',
          ),
          isA<ClipboardConnectEmpty>(),
        );
        expect(
          await readConnectionParamsFromClipboard(
            readClipboard: () async => throw Exception('clipboard unavailable'),
          ),
          isA<ClipboardConnectEmpty>(),
        );
      },
    );

    test('returns invalid for unrelated text or session deep links', () async {
      expect(
        await readConnectionParamsFromClipboard(
          readClipboard: () async => 'https://ccpocket.k9i.app/mac',
        ),
        isA<ClipboardConnectInvalid>(),
      );
      expect(
        await readConnectionParamsFromClipboard(
          readClipboard: () async =>
              'ccpocket://session/sess-123?provider=codex',
        ),
        isA<ClipboardConnectInvalid>(),
      );
    });
  });

  group('handleClipboardConnect widget flow', () {
    Widget buildHarness({
      required ClipboardTextReader readClipboard,
      ValueChanged<ConnectionParams>? onConnect,
      ValueNotifier<ConnectionParams?>? deepLinkNotifier,
    }) {
      Widget body = Builder(
        builder: (context) => ConnectForm(
          onScanQrCode: () {},
          onConnectFromClipboard: () => handleClipboardConnect(
            context,
            readClipboard: readClipboard,
            onConnect: onConnect,
          ),
        ),
      );
      if (deepLinkNotifier != null) {
        body = ConnectDeepLinkScope(notifier: deepLinkNotifier, child: body);
      }
      return MaterialApp(
        theme: AppTheme.darkTheme,
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: body),
      );
    }

    testWidgets(
      'never reads clipboard on mount; connects only on explicit user tap',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);

        var readCount = 0;
        ConnectionParams? connected;

        await tester.pumpWidget(
          buildHarness(
            readClipboard: () async {
              readCount++;
              return 'ccpocket://connect?url=ws://100.64.0.2:8765&token=abc';
            },
            onConnect: (params) => connected = params,
          ),
        );
        await tester.pumpAndSettle();

        // Must never silently touch the clipboard (avoids iOS 16+ paste prompt).
        expect(readCount, 0);
        expect(connected, isNull);

        final button = find.byKey(const ValueKey('clipboard_connect_button'));
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pumpAndSettle();

        expect(readCount, 1);
        expect(connected, isNotNull);
        expect(connected!.serverUrl, 'ws://100.64.0.2:8765');
        expect(connected!.token, 'abc');
      },
    );

    testWidgets(
      'falls back to ConnectDeepLinkScope when onConnect is omitted',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);

        final notifier = ValueNotifier<ConnectionParams?>(null);
        addTearDown(notifier.dispose);

        await tester.pumpWidget(
          buildHarness(
            deepLinkNotifier: notifier,
            readClipboard: () async =>
                'ccpocket://connect?url=ws://100.64.0.9:8765&token=tok',
          ),
        );
        await tester.pumpAndSettle();

        final button = find.byKey(const ValueKey('clipboard_connect_button'));
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pumpAndSettle();

        expect(notifier.value, isNotNull);
        expect(notifier.value!.serverUrl, 'ws://100.64.0.9:8765');
        expect(notifier.value!.token, 'tok');
      },
    );

    testWidgets('shows helpful AppToast when clipboard is empty', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      await tester.pumpWidget(buildHarness(readClipboard: () async => ''));
      await tester.pumpAndSettle();

      final button = find.byKey(const ValueKey('clipboard_connect_button'));
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.textContaining('Clipboard is empty'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });

    testWidgets('shows helpful AppToast when clipboard text is invalid', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      await tester.pumpWidget(
        buildHarness(readClipboard: () async => 'not a connection link'),
      );
      await tester.pumpAndSettle();

      final button = find.byKey(const ValueKey('clipboard_connect_button'));
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(
        find.textContaining('No CC Pocket connection link found'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });
  });
}
