import 'package:ccpocket/constants/app_constants.dart';
import 'package:ccpocket/features/setup_guide/setup_guide_screen.dart';
import 'package:ccpocket/l10n/app_localizations.dart';
import 'package:ccpocket/l10n/app_localizations_delegates.dart';
import 'package:ccpocket/services/connect_deep_link_scope.dart';
import 'package:ccpocket/services/connection_url_parser.dart';
import 'package:ccpocket/theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> pumpGuide(
  WidgetTester tester, {
  bool? localBridge,
  SetupGuidePlatform? platform,
  ThemeData? theme,
  Locale locale = const Locale('en'),
  Size surfaceSize = const Size(900, 1600),
  ValueNotifier<ConnectionParams?>? connectLinks,
  VoidCallback? onClose,
}) async {
  tester.view.physicalSize = surfaceSize;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  Widget home = SetupGuideScreen(
    localBridgeOverride: localBridge,
    platformOverride: platform,
    onClose: onClose,
  );
  if (connectLinks != null) {
    home = ConnectDeepLinkScope(notifier: connectLinks, child: home);
  }

  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      theme: theme,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

Future<int> countRemainingPages(WidgetTester tester) async {
  var pages = 1;
  while (find
      .byKey(const ValueKey('guide_next_button'))
      .evaluate()
      .isNotEmpty) {
    await tester.tap(find.byKey(const ValueKey('guide_next_button')));
    await tester.pumpAndSettle();
    pages += 1;
  }
  return pages;
}

void main() {
  test('AppConstants resolves locale-aware official docs URLs', () {
    expect(
      AppConstants.docsUrlForLocale('ja'),
      'https://ccpocket.k9i.app/ja/docs/getting-started/',
    );
    expect(
      AppConstants.docsUrlForLocale('en'),
      'https://ccpocket.k9i.app/docs/getting-started/',
    );
    expect(
      AppConstants.docsUrlForLocale('ko'),
      'https://ccpocket.k9i.app/docs/getting-started/',
    );
    expect(
      AppConstants.troubleshootingUrlForLocale('ja'),
      'https://ccpocket.k9i.app/ja/docs/troubleshooting/',
    );
    expect(
      AppConstants.troubleshootingUrlForLocale('en'),
      'https://ccpocket.k9i.app/docs/troubleshooting/',
    );
  });

  testWidgets('on macOS the guide runs the 3-step local Bridge flow', (
    tester,
  ) async {
    await pumpGuide(tester, localBridge: true);

    // Step 1: About (shows all 3 providers)
    expect(find.text('Codex'), findsOneWidget);
    expect(find.text('Claude'), findsOneWidget);
    expect(find.text('Antigravity'), findsOneWidget);

    // Step 2: Local Bridge management
    await tester.tap(find.byKey(const ValueKey('guide_next_button')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('guide_open_local_bridge_button')),
      findsOneWidget,
    );
    expect(find.text('Press "Start the Bridge"'), findsOneWidget);

    // Step 3: Mobile companion & ready (3 steps total -> 2 remaining from step 2)
    expect(await countRemainingPages(tester), 2);
    expect(find.text('ccpocket.k9i.app'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('guide_mobile_install_copy_button')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('guide_open_docs_button')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('guide_done_button')), findsOneWidget);
  });

  testWidgets(
    'on mobile the guide runs 3 streamlined steps with Mac recommendation, Homebrew accordion, and CLI tab',
    (tester) async {
      String? copiedText;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              copiedText = (call.arguments as Map)['text'] as String?;
            }
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null),
      );

      await pumpGuide(tester, localBridge: false);

      // Step 1 -> Step 2: Host setup defaults to Mac (Recommended)
      await tester.tap(find.byKey(const ValueKey('guide_next_button')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('guide_open_local_bridge_button')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('guide_mac_recommended_card')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('guide_mac_copy_link_button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('guide_mac_share_link_button')),
        findsOneWidget,
      );

      // Copy macOS download link
      expect(find.text('ccpocket.k9i.app/mac'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('guide_mac_copy_link_button')),
      );
      await tester.pump();
      expect(copiedText, AppConstants.macOSDownloadUrl);

      // Homebrew command is tucked into an expandable section
      expect(
        find.byKey(const ValueKey('guide_mac_copy_brew_button')),
        findsNothing,
      );
      await tester.tap(find.byKey(const ValueKey('guide_mac_homebrew_toggle')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('guide_mac_copy_brew_button')),
      );
      await tester.pump();
      expect(copiedText, AppConstants.macOSHomebrewCommand);

      // Switch to Linux / Windows / CLI tab
      await tester.tap(find.byKey(const ValueKey('guide_host_tab_cli')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('guide_cli_setup_content')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('guide_cli_copy_npx_button')));
      await tester.pump();
      expect(copiedText, 'npx --yes @ccpocket/bridge@latest');

      // Expand optional auto-start section
      await tester.tap(
        find.byKey(const ValueKey('guide_cli_autostart_toggle')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('guide_cli_copy_setup_button')),
        findsOneWidget,
      );

      // Step 2 -> Step 3 (final step: Connect + expandable Tailscale & Manual)
      expect(await countRemainingPages(tester), 2);
      expect(
        find.byKey(const ValueKey('guide_tailscale_toggle')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('guide_manual_connect_toggle')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('guide_open_docs_button')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('guide_done_button')), findsOneWidget);

      // Expand manual/SSH instructions
      await tester.tap(
        find.byKey(const ValueKey('guide_manual_connect_toggle')),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('ws://<host>:8765'), findsOneWidget);
    },
  );

  testWidgets(
    'mobile guide Step 3 connects directly from copied link via ConnectDeepLinkScope',
    (tester) async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.getData') {
              return <String, dynamic>{
                'text': 'ccpocket://connect?url=ws%3A%2F%2F192.168.1.50%3A8765&token=secret-token',
              };
            }
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null),
      );

      final connectLinks = ValueNotifier<ConnectionParams?>(null);
      addTearDown(connectLinks.dispose);
      var closed = false;

      await pumpGuide(
        tester,
        platform: SetupGuidePlatform.mobile,
        connectLinks: connectLinks,
        onClose: () => closed = true,
      );

      // Advance to Step 3 (final step)
      expect(await countRemainingPages(tester), 3);
      expect(
        find.byKey(const ValueKey('guide_scan_qr_button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('guide_clipboard_connect_button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('guide_ready_later_button')),
        findsOneWidget,
      );

      // Tap "Connect from copied link"
      await tester.tap(
        find.byKey(const ValueKey('guide_clipboard_connect_button')),
      );
      await tester.pumpAndSettle();

      expect(connectLinks.value?.serverUrl, 'ws://192.168.1.50:8765');
      expect(connectLinks.value?.token, 'secret-token');
      expect(closed, isTrue);
    },
  );

  testWidgets('on Linux/Windows desktop the guide shows 3-step CLI flow', (
    tester,
  ) async {
    await pumpGuide(
      tester,
      platform: SetupGuidePlatform.desktopOther,
      theme: AppTheme.darkTheme,
    );

    await tester.tap(find.byKey(const ValueKey('guide_next_button')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('guide_desktop_copy_npx_button')),
      findsOneWidget,
    );

    expect(await countRemainingPages(tester), 2);
    expect(
      find.byKey(const ValueKey('guide_mobile_install_copy_button')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('guide_open_docs_button')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('guide_done_button')), findsOneWidget);
  });

  testWidgets(
    'mobile guide renders cleanly in dark theme and narrow Japanese viewport across all 3 pages',
    (tester) async {
      await pumpGuide(
        tester,
        platform: SetupGuidePlatform.mobile,
        theme: AppTheme.darkTheme,
        locale: const Locale('ja'),
        surfaceSize: const Size(320, 640),
      );

      expect(await countRemainingPages(tester), 3);
      expect(
        find.byKey(const ValueKey('guide_open_docs_button')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('guide_done_button')), findsOneWidget);
    },
  );
}
