import 'package:ccpocket/features/chat_session/lite_mode_projection.dart';
import 'package:ccpocket/l10n/app_localizations.dart';
import 'package:ccpocket/l10n/app_localizations_delegates.dart';
import 'package:ccpocket/models/chat_display_filter.dart';
import 'package:ccpocket/models/messages.dart';
import 'package:ccpocket/providers/bridge_cubits.dart';
import 'package:ccpocket/theme/app_theme.dart';
import 'package:ccpocket/utils/session_tools.dart';
import 'package:ccpocket/widgets/bubbles/assistant_bubble.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child, {List<SessionInfo> sessions = const []}) {
  return MaterialApp(
    theme: AppTheme.darkTheme,
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: BlocProvider<ActiveSessionsCubit>(
      create: (_) => ActiveSessionsCubit(sessions, const Stream.empty()),
      child: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

SessionInfo _session(String id, {String? name, String provider = 'codex'}) {
  return SessionInfo.fromJson({
    'id': id,
    'provider': provider,
    'projectPath': '/work/app',
    'status': 'idle',
    'createdAt': '2026-12-01T00:00:00.000Z',
    'lastActivityAt': '2026-12-01T00:00:00.000Z',
    'gitBranch': 'main',
    'lastMessage': '',
    'name': ?name,
  });
}

ServerChatEntry _toolUse(String id, String name, Map<String, dynamic> input) {
  return ServerChatEntry(
    AssistantServerMessage(
      message: AssistantMessage(
        id: 'a-$id',
        role: 'assistant',
        content: [ToolUseContent(id: id, name: name, input: input)],
        model: 'm',
      ),
    ),
  );
}

void main() {
  testWidgets('shows a sent message with its recipient, not as a raw tool', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const ToolUseTile(
          name: sessionSendToolName,
          input: {'to': 'aa11', 'message': 'Scene 1 is ready'},
        ),
        sessions: [_session('aa11', name: 'Render')],
      ),
    );
    // The id the agent used is shown as the session's name.
    expect(find.text('Sent to Render'), findsOneWidget);
    expect(find.text('Scene 1 is ready'), findsOneWidget);
    expect(find.textContaining('mcp__ccpocket'), findsNothing);
    expect(find.text('No reply needed'), findsNothing);
  });

  testWidgets('marks a notice', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const ToolUseTile(
          name: sessionSendToolName,
          input: {
            'to': 'Render',
            'message': 'GPU is up',
            'expect_reply': false,
          },
        ),
      ),
    );
    expect(find.text('Sent to Render'), findsOneWidget);
    expect(find.text('No reply needed'), findsOneWidget);
  });

  testWidgets('keeps the name the agent wrote when the session is gone', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const ToolUseTile(
          name: sessionSendToolName,
          input: {'to': '@Old helper', 'message': 'hi'},
        ),
      ),
    );
    expect(find.text('Sent to Old helper'), findsOneWidget);
  });

  testWidgets('shows a look at the other sessions as one line', (tester) async {
    await tester.pumpWidget(
      _wrap(const ToolUseTile(name: sessionListToolName, input: {})),
    );
    expect(find.text('Checked the other sessions'), findsOneWidget);
  });

  testWidgets('shows a read of another session as one line', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const ToolUseTile(
          name: sessionReadToolName,
          input: {'session': '@Old helper'},
        ),
      ),
    );
    expect(find.byKey(const ValueKey('session_read_tool')), findsOneWidget);
    expect(find.text('Read the latest messages of Old helper'), findsOneWidget);
  });

  test('hides what was read from another session, not a failed read', () {
    expect(
      isRoutineSessionToolResult(
        sessionReadToolName,
        'The latest 2 message(s) of "Render" (id b; codex, working) …',
      ),
      isTrue,
    );
    expect(
      isRoutineSessionToolResult(
        sessionReadToolName,
        '"Render" (id b; codex, idle) has no messages yet.',
      ),
      isTrue,
    );
    expect(
      isRoutineSessionToolResult(
        sessionReadToolName,
        'No session "x" in this project.',
      ),
      isFalse,
    );
  });

  testWidgets('shows a postponed reply as one line', (tester) async {
    await tester.pumpWidget(
      _wrap(const ToolUseTile(name: sessionReplyLaterToolName, input: {})),
    );
    expect(find.text('Postponed the reply'), findsOneWidget);
    expect(
      isRoutineSessionToolResult(
        sessionReplyLaterToolName,
        'Your reply to "Planner" is postponed: nothing goes back …',
      ),
      isTrue,
    );
    expect(
      isRoutineSessionToolResult(
        sessionReplyLaterToolName,
        'No message from another session is waiting for your reply …',
      ),
      isFalse,
    );
  });

  test('hides only the results that repeat the card', () {
    expect(
      isRoutineSessionToolResult(
        sessionSendToolName,
        'Delivered to "Render"; it is reading it now.',
      ),
      isTrue,
    );
    expect(
      isRoutineSessionToolResult(sessionSendToolName, 'Queued for "Render"'),
      isTrue,
    );
    expect(isRoutineSessionToolResult(sessionSendToolName, ''), isTrue);
    expect(
      isRoutineSessionToolResult(sessionSendToolName, 'Held for "Render": …'),
      isFalse,
    );
    expect(
      isRoutineSessionToolResult(sessionSendToolName, 'No session "x"'),
      isFalse,
    );
    expect(
      isRoutineSessionToolResult(
        sessionListToolName,
        '1 other session(s) in this project: …',
      ),
      isTrue,
    );
    expect(isRoutineSessionToolResult('Bash', 'Delivered to x'), isFalse);
  });

  test('counts session tools as agent conversation in the display filter', () {
    final entries = <ChatEntry>[
      _toolUse('s1', sessionSendToolName, {'to': 'Render', 'message': 'x'}),
      _toolUse('s2', sessionListToolName, {}),
      _toolUse('o1', 'mcp__dart__analyze', {}),
    ];
    List<String> names(ChatDisplayFilter filter) => [
      for (final entry in liteModeEntries(entries, filter: filter))
        if (entry case ServerChatEntry(
          message: AssistantServerMessage(:final message),
        ))
          for (final part in message.content)
            if (part is ToolUseContent) part.name,
    ];
    // The recommended preset hides other tools but keeps these.
    expect(names(ChatDisplayFilter.recommended), [
      sessionSendToolName,
      sessionListToolName,
    ]);
    expect(names(ChatDisplayFilter.all.copyWith(subagents: false)), [
      'mcp__dart__analyze',
    ]);
  });
}
