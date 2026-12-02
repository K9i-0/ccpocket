import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ccpocket/features/chat_session/state/chat_session_cubit.dart';
import 'package:ccpocket/features/chat_session/state/streaming_state_cubit.dart';
import 'package:ccpocket/features/chat_session/widgets/chat_message_list.dart';
import 'package:ccpocket/l10n/app_localizations.dart';
import 'package:ccpocket/l10n/app_localizations_delegates.dart';
import 'package:ccpocket/models/messages.dart';
import 'package:ccpocket/providers/bridge_cubits.dart';
import 'package:ccpocket/services/bridge_service.dart';
import 'package:ccpocket/theme/app_theme.dart';
import 'package:ccpocket/widgets/indexed_scroll_controller.dart';
import 'package:ccpocket/widgets/message_bubble.dart';

/// Clamping (Android) and bouncing (iOS) physics restart a fling differently.
const _scrollPlatforms = TargetPlatformVariant({
  TargetPlatform.android,
  TargetPlatform.iOS,
});

void main() {
  testWidgets('width reflow retains the visible message in the first frame', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(900, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final bridge = _ScrollTestBridge();
    final streamingCubit = StreamingStateCubit();
    final chatCubit = ChatSessionCubit(
      sessionId: 'scroll-anchor',
      bridge: bridge,
      streamingCubit: streamingCubit,
    );
    final controller = IndexedScrollController();
    addTearDown(controller.dispose);
    addTearDown(chatCubit.close);
    addTearDown(streamingCubit.close);
    addTearDown(bridge.dispose);

    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [RepositoryProvider<BridgeService>.value(value: bridge)],
        child: MultiBlocProvider(
          providers: [
            BlocProvider<ChatSessionCubit>.value(value: chatCubit),
            BlocProvider<StreamingStateCubit>.value(value: streamingCubit),
            BlocProvider<FileListCubit>(
              create: (_) => FileListCubit(const [], const Stream.empty()),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: Scaffold(
              body: ChatMessageList(
                sessionId: 'scroll-anchor',
                scrollController: controller,
                httpBaseUrl: null,
                onRetryMessage: null,
                collapseToolResults: null,
                isReadingHistory: true,
              ),
            ),
          ),
        ),
      ),
    );

    bridge.emit(
      PastHistoryMessage(
        claudeSessionId: 'past',
        messages: List.generate(
          40,
          (index) => PastMessage(
            role: 'user',
            content: [
              TextContent(
                text: index == 35
                    ? 'message 35'
                    : "message $index: ${List.filled(18, 'variable length text').join(' ')}",
              ),
            ],
          ),
        ),
      ),
    );
    bridge.emit(const StatusMessage(status: ProcessStatus.idle));
    await tester.pumpAndSettle();

    final scrollFuture = controller.scrollToIndex(
      35,
      preferPosition: IndexedScrollPosition.middle,
      duration: const Duration(milliseconds: 1),
    );
    await tester.pumpAndSettle();
    await scrollFuture;
    final target = find.text('message 35', findRichText: true);
    expect(target, findsOneWidget);

    for (final width in [430.0, 862.0, 600.0, 900.0]) {
      final before = tester.getBottomLeft(target).dy;
      await tester.binding.setSurfaceSize(Size(width, 900));
      await tester.pump();
      expect(target, findsOneWidget);
      expect(
        tester.getBottomLeft(target).dy,
        closeTo(before, 1),
        reason: 'width $width',
      );
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
    }
  });

  testWidgets('streaming keeps the visible message fixed in the first frame', (
    tester,
  ) async {
    addTearDown(tester.view.resetViewInsets);
    final bridge = _ScrollTestBridge();
    final streamingCubit = StreamingStateCubit();
    final chatCubit = ChatSessionCubit(
      sessionId: 'scroll-anchor',
      bridge: bridge,
      streamingCubit: streamingCubit,
    );
    final controller = IndexedScrollController();
    addTearDown(controller.dispose);
    addTearDown(chatCubit.close);
    addTearDown(streamingCubit.close);
    addTearDown(bridge.dispose);

    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [RepositoryProvider<BridgeService>.value(value: bridge)],
        child: MultiBlocProvider(
          providers: [
            BlocProvider<ChatSessionCubit>.value(value: chatCubit),
            BlocProvider<StreamingStateCubit>.value(value: streamingCubit),
            BlocProvider<FileListCubit>(
              create: (_) => FileListCubit(const [], const Stream.empty()),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: Scaffold(
              body: ChatMessageList(
                sessionId: 'scroll-anchor',
                scrollController: controller,
                httpBaseUrl: null,
                onRetryMessage: null,
                collapseToolResults: null,
                isReadingHistory: true,
              ),
            ),
          ),
        ),
      ),
    );

    bridge.emit(
      PastHistoryMessage(
        claudeSessionId: 'past',
        messages: List.generate(
          40,
          (index) => PastMessage(
            role: 'user',
            content: [TextContent(text: 'message $index')],
          ),
        ),
      ),
    );
    bridge.emit(const StatusMessage(status: ProcessStatus.idle));
    await tester.pumpAndSettle();

    final scrollFuture = controller.scrollToIndex(
      35,
      preferPosition: IndexedScrollPosition.middle,
      duration: const Duration(milliseconds: 1),
    );
    await tester.pumpAndSettle();
    await scrollFuture;
    final target = find.text('message 35', findRichText: true);
    expect(target, findsOneWidget);

    final beforeStreamingStart = tester.getTopLeft(target).dy;
    streamingCubit.appendText('short');
    await tester.pump();
    expect(tester.getTopLeft(target).dy, closeTo(beforeStreamingStart, 1));
    await tester.pump();
    expect(tester.getTopLeft(target).dy, closeTo(beforeStreamingStart, 1));
    final streamingEntry = find.byWidgetPredicate(
      (widget) =>
          widget is ChatEntryWidget && widget.entry is StreamingChatEntry,
    );
    expect(streamingEntry, findsOneWidget);
    final before = tester.getTopLeft(target).dy;
    final offsetBefore = controller.offset;
    final streamingHeightBefore = tester.getSize(streamingEntry).height;

    streamingCubit.appendText(
      List.generate(8, (index) => '\n\nstreaming line $index').join(),
    );
    await tester.pump();

    expect(
      tester.getSize(streamingEntry).height,
      greaterThan(streamingHeightBefore),
    );
    expect(tester.getTopLeft(target).dy, closeTo(before, 1));
    expect(controller.offset, greaterThanOrEqualTo(offsetBefore));
    expect(controller.offset, lessThan(controller.position.maxScrollExtent));
    await tester.pump();
    expect(tester.getTopLeft(target).dy, closeTo(before, 1));

    final beforeDelayedUpdate = tester.getTopLeft(target).dy;
    final heightBeforeDelayedUpdate = tester.getSize(streamingEntry).height;
    streamingCubit.appendText('\n\nsmall line one\n\nsmall line two');
    await tester.pump();
    expect(
      tester.getSize(streamingEntry).height,
      closeTo(heightBeforeDelayedUpdate, 0.1),
    );
    await tester.pump(const Duration(milliseconds: 32));
    expect(
      tester.getSize(streamingEntry).height,
      greaterThan(heightBeforeDelayedUpdate),
    );
    expect(tester.getTopLeft(target).dy, closeTo(beforeDelayedUpdate, 1));

    final beforeCombinedResize = tester.getTopLeft(target).dy;
    streamingCubit.appendText('\n\nmore content during keyboard resize');
    tester.view.viewInsets = const FakeViewPadding(bottom: 120);
    await tester.pump();
    expect(tester.getTopLeft(target).dy, closeTo(beforeCombinedResize, 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'streaming keeps text fixed while reading inside its own row',
    variant: _scrollPlatforms,
    (tester) async {
      addTearDown(tester.view.resetViewInsets);
      final bridge = _ScrollTestBridge();
      final streamingCubit = StreamingStateCubit();
      final chatCubit = ChatSessionCubit(
        sessionId: 'scroll-anchor',
        bridge: bridge,
        streamingCubit: streamingCubit,
      );
      final controller = IndexedScrollController();
      addTearDown(controller.dispose);
      addTearDown(chatCubit.close);
      addTearDown(streamingCubit.close);
      addTearDown(bridge.dispose);

      streamingCubit.appendText(
        List.generate(100, (index) => 'streaming line $index').join('\n\n'),
      );
      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [RepositoryProvider<BridgeService>.value(value: bridge)],
          child: MultiBlocProvider(
            providers: [
              BlocProvider<ChatSessionCubit>.value(value: chatCubit),
              BlocProvider<StreamingStateCubit>.value(value: streamingCubit),
              BlocProvider<FileListCubit>(
                create: (_) => FileListCubit(const [], const Stream.empty()),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme,
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('en'),
              home: Scaffold(
                body: ChatMessageList(
                  sessionId: 'scroll-anchor',
                  scrollController: controller,
                  httpBaseUrl: null,
                  onRetryMessage: null,
                  collapseToolResults: null,
                  isReadingHistory: true,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      bridge.emit(
        PastHistoryMessage(
          claudeSessionId: 'past',
          messages: List.generate(
            40,
            (index) => PastMessage(
              role: 'user',
              content: [TextContent(text: 'older message $index')],
            ),
          ),
        ),
      );
      bridge.emit(const StatusMessage(status: ProcessStatus.idle));
      await tester.pump(const Duration(milliseconds: 100));

      expect(controller.position.maxScrollExtent, greaterThan(500));
      controller.jumpTo(400);
      await tester.pump();
      final streamingEntry = find.byWidgetPredicate(
        (widget) =>
            widget is ChatEntryWidget && widget.entry is StreamingChatEntry,
      );

      final topBefore = tester.getTopLeft(streamingEntry).dy;
      final offsetBefore = controller.offset;
      final streamingHeightBefore = tester.getSize(streamingEntry).height;
      streamingCubit.appendText(
        List.generate(12, (index) => '\n\nnew line $index').join(),
      );
      await tester.pump();

      final streamingHeightAfter = tester.getSize(streamingEntry).height;
      expect(tester.getTopLeft(streamingEntry).dy, closeTo(topBefore, 1));
      expect(
        controller.offset - offsetBefore,
        closeTo(streamingHeightAfter - streamingHeightBefore, 1),
      );

      final heightBeforeInlineDelta = tester.getSize(streamingEntry).height;
      final offsetBeforeInlineDelta = controller.offset;
      streamingCubit.appendText('x');
      await tester.pump();

      expect(
        tester.getSize(streamingEntry).height,
        closeTo(heightBeforeInlineDelta, 0.1),
      );
      expect(controller.offset, closeTo(offsetBeforeInlineDelta, 0.1));

      // A finger resting on the text must not let new output push it away.
      final gesture = await tester.startGesture(const Offset(200, 300));
      await gesture.moveBy(const Offset(0, -24));
      // iOS shortens the first movement of a drag; get past it so the
      // movement checked below is applied in full.
      await gesture.moveBy(const Offset(0, -12));
      await tester.pump();
      final topDuringDrag = tester.getTopLeft(streamingEntry).dy;
      final offsetDuringDrag = controller.offset;
      final heightDuringDrag = tester.getSize(streamingEntry).height;
      streamingCubit.appendText(
        List.generate(8, (index) => '\n\nmore line $index').join(),
      );
      // The first interval flushes the earlier one-character delta; the new
      // lines are rendered by the next throttled update.
      await tester.pump(const Duration(milliseconds: 32));
      await tester.pump(const Duration(milliseconds: 32));

      final growthDuringDrag =
          tester.getSize(streamingEntry).height - heightDuringDrag;
      expect(growthDuringDrag, greaterThan(100));
      expect(tester.getTopLeft(streamingEntry).dy, closeTo(topDuringDrag, 1));
      expect(
        controller.offset - offsetDuringDrag,
        closeTo(growthDuringDrag, 1),
      );

      // The drag itself keeps working from the corrected position.
      await gesture.moveBy(const Offset(0, -20));
      await tester.pump();
      expect(
        tester.getTopLeft(streamingEntry).dy,
        closeTo(topDuringDrag - 20, 1),
      );
      expect(tester.takeException(), isNull);
      await gesture.up();
    },
  );

  testWidgets(
    'streaming growth does not add to a fling in progress',
    variant: _scrollPlatforms,
    (tester) async {
      final chat = await _pumpChatReadingInsideStream(tester);
      final streamingEntry = chat.streamingEntry;

      await tester.fling(find.byType(ListView), const Offset(0, 100), 1500);
      await tester.pump(const Duration(milliseconds: 16));
      expect(chat.controller.position.isScrollingNotifier.value, isTrue);

      final topBefore = tester.getTopLeft(streamingEntry).dy;
      final heightBefore = tester.getSize(streamingEntry).height;
      chat.streamingCubit.appendText(
        List.generate(
          12,
          (index) => '\n\nlong enough to render at once $index',
        ).join(),
      );
      await tester.pump(const Duration(milliseconds: 16));

      final growth = tester.getSize(streamingEntry).height - heightBefore;
      expect(growth, greaterThan(100));
      // Only the fling moves the text, by far less than the new output.
      final moved = tester.getTopLeft(streamingEntry).dy - topBefore;
      expect(moved, greaterThan(0));
      expect(moved, lessThan(30));
      expect(chat.controller.position.isScrollingNotifier.value, isTrue);

      // The fling carries on instead of stopping at the correction.
      final topMidFling = tester.getTopLeft(streamingEntry).dy;
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.getTopLeft(streamingEntry).dy, greaterThan(topMidFling));
      expect(tester.takeException(), isNull);
    },
  );

  for (final scenario in const [
    (
      name: 'plain text',
      rich: false,
      thinking: false,
      split: false,
      tool: false,
    ),
    (
      name: 'rich markdown',
      rich: true,
      thinking: false,
      split: false,
      tool: false,
    ),
    (name: 'thinking', rich: true, thinking: true, split: false, tool: false),
    // The streaming row shows a timestamp that the committed text, coming
    // right after its own thinking block, does not.
    (
      name: 'thinking block committed first',
      rich: true,
      thinking: true,
      split: true,
      tool: false,
    ),
    (name: 'tool call', rich: true, thinking: false, split: false, tool: true),
  ]) {
    testWidgets('committing the stream keeps the text being read in place: '
        '${scenario.name}', (tester) async {
      final chat = await _pumpChatReadingInsideStream(
        tester,
        richMarkdown: scenario.rich,
        thinking: scenario.thinking ? 'weighing the options' : '',
        commitThinkingFirst: scenario.split,
      );
      final line = find.text('streaming line 25', findRichText: true);
      expect(line, findsOneWidget);
      final lineTop = tester.getTopLeft(line).dy;
      expect(lineTop, inInclusiveRange(0, 600));

      chat.bridge.emit(
        AssistantServerMessage(
          messageUuid: 'text-block',
          message: AssistantMessage(
            id: 'committed',
            role: 'assistant',
            content: [
              if (scenario.thinking && !scenario.split)
                const ThinkingContent(thinking: 'weighing the options'),
              TextContent(text: chat.streamingCubit.state.text),
              if (scenario.tool)
                const ToolUseContent(
                  id: 'tool-1',
                  name: 'Bash',
                  input: {'command': 'ls'},
                ),
            ],
            model: 'model',
          ),
        ),
      );
      await tester.pump();

      expect(chat.streamingEntry, findsNothing);
      expect(line, findsOneWidget);
      expect(tester.getTopLeft(line).dy, closeTo(lineTop, 1));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getTopLeft(line).dy, closeTo(lineTop, 1));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a taller composer does not move the text being read', (
    tester,
  ) async {
    final chat = await _pumpChatReadingInsideStream(tester);
    final line = find.text('streaming line 25', findRichText: true);
    final lineTop = tester.getTopLeft(line).dy;

    chat.bottomPadding.value = 16;
    await tester.pump();
    expect(tester.getTopLeft(line).dy, closeTo(lineTop, 1));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getTopLeft(line).dy, closeTo(lineTop, 1));

    chat.bottomPadding.value = 8;
    await tester.pump();
    expect(tester.getTopLeft(line).dy, closeTo(lineTop, 1));
    expect(tester.takeException(), isNull);
  });
}

typedef _ReadingChat = ({
  _ScrollTestBridge bridge,
  StreamingStateCubit streamingCubit,
  IndexedScrollController controller,
  ValueNotifier<double> bottomPadding,
  Finder streamingEntry,
});

/// A running session whose long streaming answer is scrolled to its middle.
Future<_ReadingChat> _pumpChatReadingInsideStream(
  WidgetTester tester, {
  bool richMarkdown = false,
  String thinking = '',
  bool commitThinkingFirst = false,
}) async {
  final bottomPadding = ValueNotifier<double>(8);
  addTearDown(bottomPadding.dispose);
  final bridge = _ScrollTestBridge();
  final streamingCubit = StreamingStateCubit();
  final chatCubit = ChatSessionCubit(
    sessionId: 'scroll-anchor',
    bridge: bridge,
    streamingCubit: streamingCubit,
  );
  final controller = IndexedScrollController();
  addTearDown(controller.dispose);
  addTearDown(chatCubit.close);
  addTearDown(streamingCubit.close);
  addTearDown(bridge.dispose);

  await tester.pumpWidget(
    MultiRepositoryProvider(
      providers: [RepositoryProvider<BridgeService>.value(value: bridge)],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ChatSessionCubit>.value(value: chatCubit),
          BlocProvider<StreamingStateCubit>.value(value: streamingCubit),
          BlocProvider<FileListCubit>(
            create: (_) => FileListCubit(const [], const Stream.empty()),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: ValueListenableBuilder<double>(
              valueListenable: bottomPadding,
              builder: (context, padding, _) => ChatMessageList(
                sessionId: 'scroll-anchor',
                scrollController: controller,
                httpBaseUrl: null,
                onRetryMessage: null,
                collapseToolResults: null,
                bottomPadding: padding,
                isReadingHistory: true,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  bridge.emit(
    PastHistoryMessage(
      claudeSessionId: 'past',
      messages: List.generate(
        40,
        (index) => PastMessage(
          role: 'user',
          content: [TextContent(text: 'older message $index')],
        ),
      ),
    ),
  );
  bridge.emit(const StatusMessage(status: ProcessStatus.running));
  await tester.pump(const Duration(milliseconds: 100));
  if (thinking.isNotEmpty) bridge.emit(ThinkingDeltaMessage(text: thinking));
  if (commitThinkingFirst) {
    // The Claude SDK delivers each content block as its own message: the
    // thinking block is committed before the text starts to stream.
    await tester.pump(const Duration(milliseconds: 50));
    bridge.emit(
      AssistantServerMessage(
        messageUuid: 'thinking-block',
        message: AssistantMessage(
          id: 'committed',
          role: 'assistant',
          content: [ThinkingContent(thinking: thinking)],
          model: 'model',
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  // Blocks above the text being read are where a streamed and a committed
  // answer are most likely to be laid out differently.
  const richBlocks =
      '# Heading\n\n'
      '```dart\nvoid main() {\n  print("hello");\n}\n```\n\n'
      '| a | b |\n| --- | --- |\n| 1 | 2 |\n| 3 | 4 |\n\n'
      '- first item\n- second item\n  - nested item\n\n'
      '> quoted text\n\n';
  bridge.emit(
    StreamDeltaMessage(
      text:
          (richMarkdown ? richBlocks : '') +
          List.generate(60, (index) => 'streaming line $index').join('\n\n'),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
  controller.jumpTo(700);
  await tester.pump(const Duration(milliseconds: 100));

  return (
    bridge: bridge,
    streamingCubit: streamingCubit,
    controller: controller,
    bottomPadding: bottomPadding,
    streamingEntry: find.byWidgetPredicate(
      (widget) =>
          widget is ChatEntryWidget && widget.entry is StreamingChatEntry,
    ),
  );
}

class _ScrollTestBridge extends BridgeService {
  final _messages = StreamController<(ServerMessage, String?)>.broadcast();

  void emit(ServerMessage message) => _messages.add((message, 'scroll-anchor'));

  @override
  Stream<ServerMessage> messagesForSession(String sessionId) => _messages.stream
      .where((event) => event.$2 == sessionId)
      .map((event) => event.$1);

  @override
  void requestSessionHistory(String sessionId) {}

  @override
  void send(ClientMessage message) {}

  @override
  void dispose() {
    _messages.close();
    super.dispose();
  }
}
