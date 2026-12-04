import 'package:ccpocket/features/chat_session/state/chat_session_cubit.dart';
import 'package:ccpocket/features/chat_session/state/streaming_state_cubit.dart';
import 'package:ccpocket/features/chat_session/widgets/chat_input_with_overlays.dart';
import 'package:ccpocket/features/prompt_history/widgets/prompt_history_sheet.dart';
import 'package:ccpocket/features/settings/state/settings_cubit.dart';
import 'package:ccpocket/l10n/app_localizations.dart';
import 'package:ccpocket/l10n/app_localizations_delegates.dart';
import 'package:ccpocket/models/messages.dart';
import 'package:ccpocket/providers/bridge_cubits.dart';
import 'package:ccpocket/services/bridge_service.dart';
import 'package:ccpocket/services/database_service.dart';
import 'package:ccpocket/services/draft_service.dart';
import 'package:ccpocket/services/prompt_history_service.dart';
import 'package:ccpocket/theme/app_theme.dart';
import 'package:ccpocket/utils/composer_tokens.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'chat_screen/helpers/chat_test_helpers.dart' show MockBridgeService;

class _History extends PromptHistoryService {
  _History(this.texts) : super(DatabaseService());

  /// Newest first.
  final List<String> texts;
  PromptHistoryFilters? lastFilters;

  @override
  Future<PromptHistoryFilters> getDefaultFilters() async =>
      const PromptHistoryFilters();

  @override
  Future<bool> getFiltersExpanded() async => false;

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
    lastFilters = filters;
    return [
      for (final (index, text) in texts.indexed)
        if (PromptHistoryService.matchesQuery(text, query))
          PromptHistoryEntry(
            id: '$index',
            text: text,
            projectPath: '/work/app',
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
            sources: [PromptHistorySource(id: '$index', bridgeId: 'bridge-a')],
          ),
    ];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const nativePasteChannel = MethodChannel('ccpocket/native_paste_bridge');
  final inputFinder = find.byKey(const ValueKey('message_input'));

  Future<(ComposerTextEditingController, ChatSessionCubit, _History)>
  pumpComposer(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(nativePasteChannel, (_) async => null);
    final bridge = MockBridgeService();
    final streaming = StreamingStateCubit();
    final chat = ChatSessionCubit(
      sessionId: 'me',
      bridge: bridge,
      streamingCubit: streaming,
    );
    final input = ComposerTextEditingController();
    final history = _History(['newest', 'two\nlines', 'oldest']);
    addTearDown(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(nativePasteChannel, null);
      await chat.close();
      await streaming.close();
      bridge.dispose();
      input.dispose();
    });
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: MultiRepositoryProvider(
          providers: [
            RepositoryProvider<BridgeService>.value(value: bridge),
            RepositoryProvider<DraftService>.value(value: DraftService(prefs)),
            RepositoryProvider<PromptHistoryService>.value(value: history),
          ],
          child: MultiBlocProvider(
            providers: [
              BlocProvider<SettingsCubit>(create: (_) => SettingsCubit(prefs)),
              BlocProvider<FileListCubit>(
                create: (_) => FileListCubit(const [], bridge.fileList),
              ),
              BlocProvider<ActiveSessionsCubit>(
                create: (_) =>
                    ActiveSessionsCubit(const [], const Stream.empty()),
              ),
              BlocProvider<ChatSessionCubit>.value(value: chat),
            ],
            child: Scaffold(
              body: Align(
                alignment: Alignment.bottomCenter,
                child: ChatInputWithOverlays(
                  sessionId: 'me',
                  status: ProcessStatus.idle,
                  onGoToLatest: () {},
                  inputController: input,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(inputFinder);
    await tester.pump();
    return (input, chat, history);
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pump();
  }

  Future<void> pressWithControl(
    WidgetTester tester,
    LogicalKeyboardKey key,
  ) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(key);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
  }

  group('prompt recall in the composer', () {
    testWidgets('↑ and ↓ step through earlier prompts and back to empty', (
      tester,
    ) async {
      final (input, _, _) = await pumpComposer(tester);

      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(input.text, 'newest');
      expect(input.selection.baseOffset, 'newest'.length);

      // A recalled prompt of several lines is still stepped over.
      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(input.text, 'two\nlines');
      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(input.text, 'oldest');
      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(input.text, 'oldest');

      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(input.text, 'newest');
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(input.text, isEmpty);
    });

    testWidgets('Ctrl+P and Ctrl+N do the same', (tester) async {
      final (input, _, _) = await pumpComposer(tester);

      await pressWithControl(tester, LogicalKeyboardKey.keyP);
      await pressWithControl(tester, LogicalKeyboardKey.keyP);
      expect(input.text, 'two\nlines');
      await pressWithControl(tester, LogicalKeyboardKey.keyN);
      expect(input.text, 'newest');
    });

    testWidgets('a draft is not replaced', (tester) async {
      final (input, _, _) = await pumpComposer(tester);

      await tester.enterText(inputFinder, 'half written');
      await tester.pump();
      await press(tester, LogicalKeyboardKey.arrowUp);
      await pressWithControl(tester, LogicalKeyboardKey.keyP);

      expect(input.text, 'half written');
    });

    testWidgets('editing a recalled prompt gives the keys back to the caret', (
      tester,
    ) async {
      final (input, _, _) = await pumpComposer(tester);

      await press(tester, LogicalKeyboardKey.arrowUp);
      await tester.enterText(inputFinder, 'newest, edited');
      await tester.pump();
      await press(tester, LogicalKeyboardKey.arrowUp);

      expect(input.text, 'newest, edited');
    });

    testWidgets('the completion list keeps its own ↑ / ↓', (tester) async {
      final (input, _, _) = await pumpComposer(tester);

      await tester.enterText(inputFinder, '/');
      await tester.pump();
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.arrowUp);

      expect(input.text, '/');
    });

    testWidgets('steps over a recalled command or mention', (tester) async {
      final (input, _, history) = await pumpComposer(tester);
      history.texts
        ..clear()
        ..addAll(['newest', '/compact', 'see @lib/main.dart', 'oldest']);

      await press(tester, LogicalKeyboardKey.arrowUp);
      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(input.text, '/compact');
      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(input.text, 'see @lib/main.dart');
      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(input.text, 'oldest');
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(input.text, '/compact');
    });

    testWidgets('↓ in an empty composer does nothing', (tester) async {
      final (input, _, history) = await pumpComposer(tester);

      await press(tester, LogicalKeyboardKey.arrowDown);

      expect(input.text, isEmpty);
      expect(history.lastFilters, isNull);
    });
  });

  group('prompt history shortcut', () {
    testWidgets('opens the sheet, and a second request closes it', (
      tester,
    ) async {
      final (_, chat, _) = await pumpComposer(tester);

      chat.requestPromptHistory();
      await tester.pumpAndSettle();
      expect(find.byType(PromptHistorySheet), findsOneWidget);
      // Desktop shows it as a floating palette, not a bottom sheet.
      expect(find.byKey(const ValueKey('desktop_palette')), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);

      chat.requestPromptHistory();
      await tester.pumpAndSettle();
      expect(find.byType(PromptHistorySheet), findsNothing);

      chat.requestPromptHistory();
      await tester.pumpAndSettle();
      expect(find.byType(PromptHistorySheet), findsOneWidget);
    });

    testWidgets('on a phone the sheet stays above the on-screen keyboard', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      try {
        final (_, chat, _) = await pumpComposer(tester);

        chat.requestPromptHistory();
        await tester.pumpAndSettle();
        tester.view.viewInsets = const FakeViewPadding(bottom: 1008);
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('desktop_palette')), findsNothing);
        expect(find.byType(BottomSheet), findsOneWidget);

        const keyboardTop = 844.0 - 336.0;
        final sheet = tester.getRect(find.byType(PromptHistorySheet));
        expect(sheet.bottom, lessThanOrEqualTo(keyboardTop));
        for (final text in ['newest', 'oldest']) {
          final row = tester.getRect(find.text(text));
          expect(row.bottom, lessThanOrEqualTo(keyboardTop));
        }
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('a selected prompt leaves the composer focused, caret at end', (
      tester,
    ) async {
      final (input, chat, _) = await pumpComposer(tester);
      // Opened with the mouse: the composer does not have focus beforehand.
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();

      chat.requestPromptHistory();
      await tester.pumpAndSettle();
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(input.text, 'two\nlines');
      expect(
        input.selection,
        const TextSelection.collapsed(offset: 'two\nlines'.length),
      );
      final field = tester.widget<EditableText>(
        find.descendant(of: inputFinder, matching: find.byType(EditableText)),
      );
      expect(field.focusNode.hasPrimaryFocus, isTrue);

      // Typing continues at the end.
      tester.testTextInput.enterText('two\nlines!');
      await tester.pump();
      expect(input.text, 'two\nlines!');
    });

    testWidgets('search, select with the keyboard, and land in the composer', (
      tester,
    ) async {
      final (input, chat, _) = await pumpComposer(tester);

      chat.requestPromptHistory();
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('prompt_history_search_field')),
        'o',
      );
      await tester.pumpAndSettle();
      // 'two\nlines' and 'oldest' match; move to the second and insert it.
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(find.byType(PromptHistorySheet), findsNothing);
      expect(input.text, 'oldest');
    });
  });
}
