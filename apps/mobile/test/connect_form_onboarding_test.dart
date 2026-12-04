import 'package:ccpocket/constants/app_constants.dart';
import 'package:ccpocket/features/session_list/widgets/connect_form.dart';
import 'package:ccpocket/features/session_list/widgets/machine_list.dart';
import 'package:ccpocket/features/session_list/widgets/macos_native_app_banner.dart';
import 'package:ccpocket/l10n/app_localizations.dart';
import 'package:ccpocket/l10n/app_localizations_delegates.dart';
import 'package:ccpocket/models/machine.dart';
import 'package:ccpocket/theme/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

MachineWithStatus _sampleMachine() => MachineWithStatus(
  machine: Machine(
    id: 'm1',
    name: 'Home Mac',
    host: '100.64.0.1',
    port: 8765,
    lastConnected: DateTime.utc(2026, 11, 29),
  ),
);

Widget _wrapApp(
  Widget child, {
  Locale locale = const Locale('en'),
  ThemeData? theme,
}) => MaterialApp(
  theme: theme ?? AppTheme.darkTheme,
  locale: locale,
  localizationsDelegates: appLocalizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  group('AppConstants URLs', () {
    test('point to sozoro.k9i.app and sozoro.k9i.app/mac', () {
      expect(AppConstants.installUrl, 'https://sozoro.k9i.app');
      expect(AppConstants.shareUrl, 'https://sozoro.k9i.app');
      expect(AppConstants.macOSDownloadUrl, 'https://sozoro.k9i.app/mac');
    });
  });

  group('ConnectForm mobile onboarding', () {
    testWidgets(
      'first-run mobile layout highlights setup guide, QR, clipboard, demo, and manual link',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);

        var scanTapped = false;
        var clipboardTapped = false;
        var guideTapped = false;
        var addMachineTapped = false;

        await tester.pumpWidget(
          _wrapApp(
            ConnectForm(
              onScanQrCode: () => scanTapped = true,
              onConnectFromClipboard: () => clipboardTapped = true,
              onViewSetupGuide: () => guideTapped = true,
              onConnectToMachine: (_) {},
              onStartMachine: (_) {},
              onEditMachine: (_) {},
              onDeleteMachine: (_) {},
              onAddMachine: () => addMachineTapped = true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('onboarding_setup_host_card')),
          findsOneWidget,
        );
        expect(find.byType(MachineList), findsNothing);
        expect(
          find.byKey(const ValueKey('setup_guide_button')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('scan_qr_button')), findsOneWidget);
        expect(
          find.byKey(const ValueKey('clipboard_connect_button')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('demo_try_button')), findsOneWidget);
        expect(
          find.byKey(const ValueKey('onboarding_manual_add_machine_button')),
          findsOneWidget,
        );

        await tester.ensureVisible(
          find.byKey(const ValueKey('setup_guide_button')),
        );
        await tester.tap(find.byKey(const ValueKey('setup_guide_button')));
        expect(guideTapped, isTrue);

        await tester.ensureVisible(
          find.byKey(const ValueKey('scan_qr_button')),
        );
        await tester.tap(find.byKey(const ValueKey('scan_qr_button')));
        expect(scanTapped, isTrue);

        await tester.ensureVisible(
          find.byKey(const ValueKey('clipboard_connect_button')),
        );
        await tester.tap(
          find.byKey(const ValueKey('clipboard_connect_button')),
        );
        expect(clipboardTapped, isTrue);

        await tester.ensureVisible(
          find.byKey(const ValueKey('onboarding_manual_add_machine_button')),
        );
        await tester.tap(
          find.byKey(const ValueKey('onboarding_manual_add_machine_button')),
        );
        expect(addMachineTapped, isTrue);
      },
    );

    testWidgets(
      'returning mobile user with saved machines sees MachineList front and center',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);

        await tester.pumpWidget(
          _wrapApp(
            ConnectForm(
              machines: [_sampleMachine()],
              onScanQrCode: () {},
              onConnectFromClipboard: () {},
              onViewSetupGuide: () {},
              onConnectToMachine: (_) {},
              onStartMachine: (_) {},
              onEditMachine: (_) {},
              onDeleteMachine: (_) {},
              onAddMachine: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(MachineList), findsOneWidget);
        expect(find.text('Home Mac'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('onboarding_setup_host_card')),
          findsNothing,
        );
        expect(find.byKey(const ValueKey('scan_qr_button')), findsOneWidget);
        expect(
          find.byKey(const ValueKey('clipboard_connect_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('setup_guide_button')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'first-run macOS layout shows hero card with local bridge CTA',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);

        await tester.pumpWidget(
          _wrapApp(
            ConnectForm(
              showLocalBridge: true,
              onScanQrCode: () {},
              onViewSetupGuide: () {},
              onAddMachine: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('onboarding_mac_hero_card')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('connect_local_bridge_button')),
          findsOneWidget,
        );
        expect(find.text('Bridge on this Mac'), findsOneWidget);
        expect(find.byKey(const ValueKey('demo_try_button')), findsOneWidget);
        expect(
          find.byKey(const ValueKey('setup_guide_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('onboarding_manual_add_machine_button')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('scan_qr_button')), findsNothing);

        // Manual add is a normal path on the Mac; the review-only demo is
        // the least prominent entry and sits below it.
        final manualAdd = find.byKey(
          const ValueKey('onboarding_manual_add_machine_button'),
        );
        final demo = find.byKey(const ValueKey('demo_try_button'));
        expect(manualAdd.evaluate().single.widget, isA<OutlinedButton>());
        expect(demo.evaluate().single.widget, isA<TextButton>());
        expect(
          tester.getTopLeft(manualAdd).dy,
          lessThan(tester.getTopLeft(demo).dy),
        );
      },
    );

    for (final locale in const [
      Locale('en'),
      Locale('ja'),
      Locale('zh'),
      Locale('ko'),
    ]) {
      testWidgets(
        'mobile onboarding renders without overflow on 320px @ 1.8x (${locale.languageCode})',
        (tester) async {
          debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
          tester.view.physicalSize = const Size(320, 640);
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = 1.8;
          addTearDown(() {
            debugDefaultTargetPlatformOverride = null;
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
            tester.platformDispatcher.clearTextScaleFactorTestValue();
          });

          await tester.pumpWidget(
            _wrapApp(
              ConnectForm(
                onScanQrCode: () {},
                onConnectFromClipboard: () {},
                onViewSetupGuide: () {},
                onConnectToMachine: (_) {},
                onStartMachine: (_) {},
                onEditMachine: (_) {},
                onDeleteMachine: (_) {},
                onAddMachine: () {},
              ),
              locale: locale,
              theme: locale.languageCode == 'en'
                  ? AppTheme.lightTheme
                  : AppTheme.darkTheme,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        },
      );
    }
  });

  group('MachineList localization', () {
    final expectedLabels = <String, String>{
      'en': 'Add Machine',
      'ja': 'マシンを追加',
      'zh': '添加设备',
      'ko': '컴퓨터 추가',
    };

    for (final entry in expectedLabels.entries) {
      testWidgets('empty MachineList shows localized button for ${entry.key}', (
        tester,
      ) async {
        await tester.pumpWidget(
          _wrapApp(
            MachineList(
              machines: const [],
              onConnect: (_) {},
              onStart: (_) {},
              onEdit: (_) {},
              onDelete: (_) {},
              onAddMachine: () {},
            ),
            locale: Locale(entry.key),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(entry.value), findsOneWidget);
      });
    }
  });

  group('MacOSNativeAppBanner', () {
    testWidgets('uses sozoro.k9i.app/mac wording instead of GitHub Releases', (
      tester,
    ) async {
      await tester.pumpWidget(_wrapApp(const MacOSNativeAppBanner()));
      await tester.pumpAndSettle();

      expect(find.textContaining('sozoro.k9i.app/mac'), findsOneWidget);
      expect(find.text('Open Mac Download Page'), findsOneWidget);
      expect(find.textContaining('GitHub Releases'), findsNothing);
    });
  });
}
