import 'package:ccpocket/features/settings/widgets/app_icon_bottom_sheet.dart';
import 'package:ccpocket/l10n/app_localizations.dart';
import 'package:ccpocket/l10n/app_localizations_delegates.dart';
import 'package:ccpocket/models/app_icon.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _buildTestApp({
  required bool isSupporter,
  required ValueChanged<AppIconVariant> onChanged,
  required VoidCallback onSupporterRequired,
}) {
  return MaterialApp(
    locale: const Locale('ja'),
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Builder(
      builder: (context) => Scaffold(
        body: ElevatedButton(
          onPressed: () => showAppIconBottomSheet(
            context: context,
            current: AppIconVariant.defaultIcon,
            isSupporter: isSupporter,
            onChanged: onChanged,
            onSupporterRequired: onSupporterRequired,
          ),
          child: const Text('Open'),
        ),
      ),
    ),
  );
}

void main() {
  group('AppIconBottomSheet', () {
    testWidgets('shows supporter divider between dark and supporter icons', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildTestApp(
          isSupporter: false,
          onChanged: (_) {},
          onSupporterRequired: () {},
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(tester.element(find.byType(Scaffold).last));

      expect(find.text('ダーク・グロー'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('app_icon_supporter_divider')),
        findsOneWidget,
      );
      expect(find.text(l.appIconSupporterSectionLabel), findsOneWidget);
      expect(find.text('ライト・テーマ色'), findsOneWidget);
      expect(find.text('ダーク・テーマ色'), findsOneWidget);
      expect(find.text('ライト・単色'), findsOneWidget);
      expect(find.text('ダーク・単色'), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline), findsNWidgets(5));
    });

    testWidgets('non-supporter tap opens supporter flow for locked icons', (
      tester,
    ) async {
      AppIconVariant? selected;
      var supporterRequired = 0;

      await tester.pumpWidget(
        _buildTestApp(
          isSupporter: false,
          onChanged: (icon) => selected = icon,
          onSupporterRequired: () => supporterRequired++,
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('app_icon_option_light_theme')),
      );
      await tester.pumpAndSettle();

      expect(selected, isNull);
      expect(supporterRequired, 1);
    });

    testWidgets('supporter can select supporter icon directly', (tester) async {
      AppIconVariant? selected;
      var supporterRequired = 0;

      await tester.pumpWidget(
        _buildTestApp(
          isSupporter: true,
          onChanged: (icon) => selected = icon,
          onSupporterRequired: () => supporterRequired++,
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('app_icon_option_dark_mono')));
      await tester.pumpAndSettle();

      expect(selected, AppIconVariant.darkMono);
      expect(supporterRequired, 0);
    });
  });
}
