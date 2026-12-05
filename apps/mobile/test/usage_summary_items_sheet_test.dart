import 'package:ccpocket/features/session_list/widgets/running_sessions_header.dart';
import 'package:ccpocket/features/settings/state/settings_cubit.dart';
import 'package:ccpocket/features/settings/state/settings_state.dart';
import 'package:ccpocket/features/settings/widgets/usage_summary_items_bottom_sheet.dart';
import 'package:ccpocket/l10n/app_localizations.dart';
import 'package:ccpocket/l10n/app_localizations_delegates.dart';
import 'package:ccpocket/models/messages.dart';
import 'package:ccpocket/models/usage_summary_items.dart';
import 'package:ccpocket/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _claude = UsageInfo(
  provider: 'claude',
  fiveHour: UsageWindow(utilization: 3, resetsAt: ''),
  sevenDay: UsageWindow(utilization: 8, resetsAt: ''),
  modelWindows: [
    UsageModelWindow(label: 'Fable', utilization: 28, resetsAt: ''),
  ],
);
const _gemini = UsageInfo(
  provider: 'antigravity',
  label: 'Gemini Models',
  fiveHour: UsageWindow(utilization: 1, resetsAt: ''),
  sevenDay: UsageWindow(utilization: 12, resetsAt: ''),
);
const _others = UsageInfo(
  provider: 'antigravity',
  label: 'Claude and GPT models',
  fiveHour: UsageWindow(utilization: 40, resetsAt: ''),
);

/// The header row is inset 2px inside a list 236px wide.
const _rowWidth = 234.0;

typedef _Saved = ({List<UsageSummaryItem>? items, bool smart});

Widget _buildSheet({
  required void Function(_Saved saved) onSaved,
  List<UsageSummaryItem>? initialItems,
  bool initialSmart = true,
  List<UsageInfo> providers = const [_claude, _gemini, _others],
  double width = 400,
  bool useAmbientMediaQuery = false,
}) {
  return MaterialApp(
    useInheritedMediaQuery: useAmbientMediaQuery,
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('ja'),
    theme: AppTheme.darkTheme,
    home: Scaffold(
      body: Center(
        child: SizedBox(
          width: width,
          child: UsageSummaryItemsSheetContent(
            providers: providers,
            hiddenUsageKeys: const {},
            providerOrder: Provider.values,
            displayMode: UsageDisplayMode.remaining,
            initialItems: initialItems,
            initialSmart: initialSmart,
            onSaved: (items, smart) => onSaved((items: items, smart: smart)),
          ),
        ),
      ),
    ),
  );
}

Finder _chip(String usageKey, String window) =>
    find.byKey(ValueKey('usage_summary_item_chip_${usageKey}_$window'));

Finder _inPreview(Finder finder) => find.descendant(
  of: find.byKey(const ValueKey('usage_summary_preview')),
  matching: finder,
);

void main() {
  setUp(() => RunningSessionsHeader.lastListWidth = null);

  Future<void> useTallSurface(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  group('usage summary items sheet', () {
    testWidgets('previews the header and follows the picked windows', (
      tester,
    ) async {
      await useTallSurface(tester);
      await tester.pumpWidget(_buildSheet(onSaved: (_) {}));

      // The preview is the list header itself, status label included.
      expect(
        _inPreview(find.byKey(const ValueKey('running_sessions_header'))),
        findsOneWidget,
      );
      expect(_inPreview(find.text('実行中')), findsOneWidget);
      // Default: 5h of each tool, one Antigravity group.
      expect(
        _inPreview(find.text('5h 97%', findRichText: true)),
        findsOneWidget,
      );
      expect(
        _inPreview(find.text('5h 99%', findRichText: true)),
        findsOneWidget,
      );
      expect(
        _inPreview(find.text('Fable 72%', findRichText: true)),
        findsNothing,
      );

      await tester.tap(_chip('claude', '1w'));
      await tester.tap(_chip('claude', 'model:Fable'));
      await tester.tap(_chip('antigravity:Claude and GPT models', '5h'));
      await tester.pump();

      expect(
        _inPreview(find.text('1w 92%', findRichText: true)),
        findsOneWidget,
      );
      expect(
        _inPreview(find.text('Fable 72%', findRichText: true)),
        findsOneWidget,
      );
      // Two Antigravity groups: each is named, and nothing throws on the
      // repeated provider.
      expect(_inPreview(find.text('Gemini')), findsOneWidget);
      expect(_inPreview(find.text('Claude·GPT')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('lays the preview out at the width of the list', (
      tester,
    ) async {
      await useTallSurface(tester);
      RunningSessionsHeader.lastListWidth = 236;
      await tester.pumpWidget(_buildSheet(onSaved: (_) {}, width: 600));

      final header = _inPreview(
        find.byKey(const ValueKey('running_sessions_header')),
      );
      expect(tester.getSize(header).width, closeTo(_rowWidth, 0.01));

      // Everything on: the line shrinks to fit instead of overflowing.
      for (final (key, window) in [
        ('claude', '1w'),
        ('claude', 'model:Fable'),
        ('antigravity:Gemini Models', '1w'),
        ('antigravity:Claude and GPT models', '5h'),
      ]) {
        await tester.tap(_chip(key, window));
      }
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(header).width, closeTo(_rowWidth, 0.01));
    });

    testWidgets('smart display collapses an exhausted tool in the preview', (
      tester,
    ) async {
      const exhausted = UsageInfo(
        provider: 'claude',
        fiveHour: UsageWindow(utilization: 3, resetsAt: ''),
        sevenDay: UsageWindow(utilization: 100, resetsAt: ''),
      );
      await tester.pumpWidget(
        _buildSheet(onSaved: (_) {}, providers: const [exhausted]),
      );
      expect(
        _inPreview(find.text('1w 0%', findRichText: true)),
        findsOneWidget,
      );
      expect(_inPreview(find.text('5h 97%', findRichText: true)), findsNothing);

      await tester.tap(
        find.byKey(const ValueKey('usage_summary_smart_toggle')),
      );
      await tester.pump();
      expect(
        _inPreview(find.text('5h 97%', findRichText: true)),
        findsOneWidget,
      );
      expect(_inPreview(find.text('1w 0%', findRichText: true)), findsNothing);
    });

    testWidgets('saves the picked windows in display order', (tester) async {
      await useTallSurface(tester);
      _Saved? saved;
      await tester.pumpWidget(_buildSheet(onSaved: (value) => saved = value));

      await tester.tap(_chip('claude', 'model:Fable'));
      await tester.tap(_chip('antigravity:Gemini Models', '5h'));
      await tester.tap(
        find.byKey(const ValueKey('usage_summary_items_save_button')),
      );

      expect(saved!.items, const [
        UsageSummaryItem(usageKey: 'claude', window: '5h'),
        UsageSummaryItem(usageKey: 'claude', window: 'model:Fable'),
      ]);
      expect(saved!.smart, isTrue);
    });

    testWidgets('an untouched default stays not customized', (tester) async {
      _Saved? saved;
      await tester.pumpWidget(_buildSheet(onSaved: (value) => saved = value));
      await tester.tap(
        find.byKey(const ValueKey('usage_summary_items_save_button')),
      );
      expect(saved, isNotNull);
      expect(saved!.items, isNull);
    });

    testWidgets('reset restores the default and smart display', (tester) async {
      await useTallSurface(tester);
      _Saved? saved;
      await tester.pumpWidget(
        _buildSheet(
          onSaved: (value) => saved = value,
          initialItems: const [
            UsageSummaryItem(usageKey: 'claude', window: '1w'),
          ],
          initialSmart: false,
        ),
      );
      await tester.tap(
        find.byKey(const ValueKey('usage_summary_items_reset_button')),
      );
      expect(saved!.items, isNull);
      expect(saved!.smart, isTrue);
    });

    testWidgets('matches the list width when the sheet is as wide', (
      tester,
    ) async {
      // On a phone the list is the screen minus its 12px padding.
      RunningSessionsHeader.lastListWidth = 376;
      await tester.pumpWidget(_buildSheet(onSaved: (_) {}, width: 400));
      final header = _inPreview(
        find.byKey(const ValueKey('running_sessions_header')),
      );
      expect(tester.getSize(header).width, closeTo(374, 0.01));
    });

    testWidgets('fits at the largest text size', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(400, 800),
            textScaler: TextScaler.linear(3),
          ),
          child: _buildSheet(onSaved: (_) {}, useAmbientMediaQuery: true),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('offers 5h for a tool that reports no 5h window right now', (
      tester,
    ) async {
      const weeklyOnly = UsageInfo(
        provider: 'claude',
        sevenDay: UsageWindow(utilization: 8, resetsAt: ''),
      );
      await tester.pumpWidget(
        _buildSheet(onSaved: (_) {}, providers: const [weeklyOnly]),
      );
      // The 5h window comes back later, so it stays selectable; meanwhile
      // the header shows 1w in its place.
      expect(tester.widget<FilterChip>(_chip('claude', '5h')).selected, isTrue);
      expect(
        tester.widget<FilterChip>(_chip('claude', '1w')).selected,
        isFalse,
      );
      expect(
        _inPreview(find.text('1w 92%', findRichText: true)),
        findsOneWidget,
      );
    });

    testWidgets('keeps a saved window the Bridge no longer reports', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildSheet(
          onSaved: (_) {},
          providers: const [_gemini],
          initialItems: const [
            UsageSummaryItem(usageKey: 'claude', window: 'model:Fable'),
          ],
        ),
      );
      expect(_chip('claude', 'model:Fable'), findsOneWidget);
    });
  });

  group('SettingsCubit usage summary', () {
    test('persists the picked windows and smart display', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cubit = SettingsCubit(prefs);
      expect(cubit.state.usageSummaryItems, isNull);
      expect(cubit.state.usageSummarySmart, isTrue);

      const items = [
        UsageSummaryItem(usageKey: 'claude', window: 'model:Fable'),
        UsageSummaryItem(usageKey: 'antigravity:Gemini Models', window: '1w'),
      ];
      cubit.setUsageSummaryItems(items);
      cubit.setUsageSummarySmart(false);
      await cubit.close();

      final restored = SettingsCubit(prefs);
      expect(restored.state.usageSummaryItems, items);
      expect(restored.state.usageSummarySmart, isFalse);

      restored.setUsageSummaryItems(null);
      await restored.close();
      expect(SettingsCubit(prefs).state.usageSummaryItems, isNull);
    });
  });
}
