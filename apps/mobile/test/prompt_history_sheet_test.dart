import 'package:ccpocket/features/prompt_history/widgets/prompt_history_sheet.dart';
import 'package:ccpocket/l10n/app_localizations.dart';
import 'package:ccpocket/l10n/app_localizations_delegates.dart';
import 'package:ccpocket/services/bridge_service.dart';
import 'package:ccpocket/services/database_service.dart';
import 'package:ccpocket/services/prompt_history_service.dart';
import 'package:ccpocket/theme/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('does not implicitly filter to the open project', (tester) async {
    final service = _FakePromptHistoryService(
      defaultFilters: const PromptHistoryFilters(),
      entries: [
        _entry(id: 'current', text: 'current prompt', projectPath: '/repo/a'),
        _entry(id: 'other', text: 'other prompt', projectPath: '/repo/b'),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PromptHistorySheet(
            service: service,
            currentProjectPath: '/repo/a',
            onSelect: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(service.lastProjectPath, isNull);
    expect(service.projectPathsRequestCount, 0);
    expect(find.text('current prompt'), findsOneWidget);
    expect(find.text('other prompt'), findsOneWidget);
    expect(find.text('All'), findsNothing);
  });

  testWidgets('restores expanded filter controls preference', (tester) async {
    final service = _FakePromptHistoryService(
      defaultFilters: const PromptHistoryFilters(),
      filtersExpanded: true,
      entries: [
        _entry(id: 'current', text: 'current prompt', projectPath: '/repo/a'),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PromptHistorySheet(
            service: service,
            currentProjectPath: '/repo/a',
            onSelect: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('prompt_history_self_filter_chip')),
      findsOneWidget,
    );
  });

  testWidgets('persists expanded filter controls preference', (tester) async {
    final service = _FakePromptHistoryService(
      defaultFilters: const PromptHistoryFilters(),
      entries: [
        _entry(id: 'current', text: 'current prompt', projectPath: '/repo/a'),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PromptHistorySheet(
            service: service,
            currentProjectPath: '/repo/a',
            onSelect: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('prompt_history_filter_button')),
    );
    await tester.pumpAndSettle();

    expect(service.lastFiltersExpanded, isTrue);
    expect(
      find.byKey(const ValueKey('prompt_history_self_filter_chip')),
      findsOneWidget,
    );
  });

  testWidgets('filters to the open project when persisted filter is on', (
    tester,
  ) async {
    final service = _FakePromptHistoryService(
      defaultFilters: const PromptHistoryFilters(currentProjectOnly: true),
      entries: [
        _entry(id: 'current', text: 'current prompt', projectPath: '/repo/a'),
        _entry(id: 'other', text: 'other prompt', projectPath: '/repo/b'),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PromptHistorySheet(
            service: service,
            currentProjectPath: '/repo/a',
            onSelect: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(service.lastProjectPath, isNull);
    expect(find.text('current prompt'), findsOneWidget);
    expect(find.text('other prompt'), findsNothing);
  });

  testWidgets('hides project labels in history rows', (tester) async {
    final service = _FakePromptHistoryService(
      defaultFilters: const PromptHistoryFilters(),
      entries: [
        _entry(
          id: 'current',
          text: 'current prompt',
          projectPath: '/repo/alpha-project',
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PromptHistorySheet(
            service: service,
            currentProjectPath: '/repo/alpha-project',
            onSelect: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('current prompt'), findsOneWidget);
    expect(find.text('alpha-project'), findsNothing);
  });

  testWidgets('applies favorite and delete to all merged sources', (
    tester,
  ) async {
    final sources = const [
      PromptHistorySource(id: 'ph_a', bridgeId: 'bridge-a'),
      PromptHistorySource(id: 'ph_b', bridgeId: 'bridge-b'),
    ];
    final service = _FakePromptHistoryService(
      defaultFilters: const PromptHistoryFilters(),
      entries: [
        _entry(
          id: 'merged',
          text: 'LGTMコミットして',
          projectPath: '/repo/a',
          sources: sources,
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PromptHistorySheet(service: service, onSelect: (_) {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('prompt_history_item_merged')),
        matching: find.byIcon(Icons.star_border),
      ),
    );
    await tester.pumpAndSettle();

    expect(service.lastFavoriteId, 'merged');
    expect(service.lastFavoriteSources, sources);

    await tester.drag(
      find.byKey(const ValueKey('prompt_history_item_merged')),
      const Offset(-300, 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();

    expect(service.lastDeleteId, 'merged');
    expect(service.lastDeleteSources, sources);
  });

  testWidgets('shows open project hint when project filter has no results', (
    tester,
  ) async {
    final service = _FakePromptHistoryService(
      defaultFilters: const PromptHistoryFilters(currentProjectOnly: true),
      entries: [_entry(id: 'old', text: 'old prompt', projectPath: '')],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PromptHistorySheet(
            service: service,
            currentProjectPath: '/repo/a',
            onSelect: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('old prompt'), findsNothing);
    expect(
      find.byKey(const ValueKey('prompt_history_open_project_empty_hint')),
      findsOneWidget,
    );
  });

  group('keyboard', () {
    Future<List<String>> pumpSheet(
      WidgetTester tester,
      _FakePromptHistoryService service,
    ) async {
      final selected = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  builder: (_) => PromptHistorySheet(
                    service: service,
                    currentProjectPath: '/repo/a',
                    onSelect: selected.add,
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
      return selected;
    }

    _FakePromptHistoryService threePrompts() => _FakePromptHistoryService(
      defaultFilters: const PromptHistoryFilters(),
      entries: [
        _entry(id: 'a', text: 'fix the login bug', projectPath: '/repo/a'),
        _entry(id: 'b', text: 'write release notes', projectPath: '/repo/a'),
        _entry(id: 'c', text: 'fix flaky test', projectPath: '/repo/a'),
      ],
    );

    testWidgets('Enter inserts the first prompt without moving', (
      tester,
    ) async {
      final selected = await pumpSheet(tester, threePrompts());

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(selected, ['fix the login bug']);
      expect(find.byType(PromptHistorySheet), findsNothing);
    });

    testWidgets('arrows and Ctrl+N / Ctrl+P move the selection', (
      tester,
    ) async {
      final selected = await pumpSheet(tester, threePrompts());

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyN); // stays on the last
      await tester.sendKeyEvent(LogicalKeyboardKey.keyP);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(selected, ['write release notes']);
    });

    testWidgets('typing narrows the list and restarts the selection', (
      tester,
    ) async {
      final selected = await pumpSheet(tester, threePrompts());

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.enterText(
        find.byKey(const ValueKey('prompt_history_search_field')),
        'FIX test',
      );
      await tester.pumpAndSettle();

      expect(find.text('fix flaky test'), findsOneWidget);
      expect(find.text('fix the login bug'), findsNothing);
      expect(find.text('write release notes'), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(selected, ['fix flaky test']);
    });

    testWidgets('on a phone nothing is selected until a key moves it', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        final selected = await pumpSheet(tester, threePrompts());

        expect(
          find.byKey(const ValueKey('prompt_history_keyboard_hint')),
          findsNothing,
        );
        // The on-screen keyboard stays down: the search field is not focused.
        expect(tester.testTextInput.isVisible, isFalse);

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(selected, isEmpty);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(selected, ['write release notes']);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('a search without matches says so and Enter does nothing', (
      tester,
    ) async {
      final selected = await pumpSheet(tester, threePrompts());

      await tester.enterText(
        find.byKey(const ValueKey('prompt_history_search_field')),
        'nothing like this',
      );
      await tester.pumpAndSettle();
      expect(find.text('No matching prompts'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(selected, isEmpty);
      expect(find.byType(PromptHistorySheet), findsOneWidget);
    });
  });
}

class _FakePromptHistoryService extends PromptHistoryService {
  final PromptHistoryFilters defaultFilters;
  final bool filtersExpanded;
  final List<PromptHistoryEntry> entries;

  String? lastProjectPath;
  PromptHistoryFilters? lastFilters;
  bool? lastFiltersExpanded;
  String? lastFavoriteId;
  List<PromptHistorySource>? lastFavoriteSources;
  String? lastDeleteId;
  List<PromptHistorySource>? lastDeleteSources;
  int projectPathsRequestCount = 0;

  _FakePromptHistoryService({
    required this.defaultFilters,
    this.filtersExpanded = false,
    required this.entries,
  }) : super(DatabaseService());

  @override
  Future<PromptHistoryFilters> getDefaultFilters() async => defaultFilters;

  @override
  Future<void> setDefaultFilters(PromptHistoryFilters filters) async {}

  @override
  Future<bool> getFiltersExpanded() async => filtersExpanded;

  @override
  Future<void> setFiltersExpanded(bool value) async {
    lastFiltersExpanded = value;
  }

  @override
  Future<bool> toggleFavorite(
    String id, {
    List<PromptHistorySource> sources = const [],
    BridgeService? bridgeService,
  }) async {
    lastFavoriteId = id;
    lastFavoriteSources = sources;
    return true;
  }

  @override
  Future<void> delete(
    String id, {
    List<PromptHistorySource> sources = const [],
    BridgeService? bridgeService,
  }) async {
    lastDeleteId = id;
    lastDeleteSources = sources;
  }

  @override
  Future<List<String>> getProjectPaths() async {
    projectPathsRequestCount += 1;
    return entries.map((entry) => entry.projectPath).toSet().toList();
  }

  @override
  Future<List<PromptHistoryEntry>> getPrompts({
    PromptSortOrder sort = PromptSortOrder.recency,
    String? projectPath,
    PromptHistoryFilters filters = const PromptHistoryFilters(),
    String? currentSessionId,
    String? currentProjectPath,
    String? currentProjectId,
    String? currentBridgeId,
    String query = '',
    int limit = 30,
    int offset = 0,
  }) async {
    lastProjectPath = projectPath;
    lastFilters = filters;
    return entries
        .where(
          (entry) => PromptHistoryService.matchesFilters(
            entry,
            projectPath: projectPath,
            filters: filters,
            clientId: 'phone',
            currentProjectPath: currentProjectPath,
            currentProjectId: currentProjectId,
            currentBridgeId: currentBridgeId,
          ),
        )
        .where((entry) => PromptHistoryService.matchesQuery(entry.text, query))
        .skip(offset)
        .take(limit)
        .toList();
  }
}

PromptHistoryEntry _entry({
  required String id,
  required String text,
  required String projectPath,
  List<PromptHistorySource>? sources,
}) {
  return PromptHistoryEntry(
    id: id,
    text: text,
    projectPath: projectPath,
    useCount: 1,
    isFavorite: false,
    createdAt: DateTime.utc(2026),
    lastUsedAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
    commandKind: 'none',
    bridgeIds: const ['bridge-a'],
    bridgeNames: const ['Bridge A'],
    clientStats: const {},
    sessionStats: const {},
    sources: sources ?? [PromptHistorySource(id: id, bridgeId: 'bridge-a')],
  );
}
