import 'dart:async';
import 'dart:convert';

import 'package:ccpocket/features/chat_session/widgets/session_inbox_panel.dart';
import 'package:ccpocket/l10n/app_localizations.dart';
import 'package:ccpocket/l10n/app_localizations_delegates.dart';
import 'package:ccpocket/models/messages.dart';
import 'package:ccpocket/providers/bridge_cubits.dart';
import 'package:ccpocket/services/bridge_service.dart';
import 'package:ccpocket/theme/app_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'chat_screen/helpers/chat_test_helpers.dart' show MockBridgeService;

Map<String, dynamic> _item(String id, String kind, String name, String text) =>
    {
      'id': id,
      'kind': kind,
      'from': {'sessionId': 's-$id', 'name': name, 'provider': 'codex'},
      'preview': text,
      'createdAt': '2026-12-01T00:00:00.000Z',
    };

SessionInfo _session(
  String id, {
  List<Map<String, dynamic>> inbox = const [],
  bool held = false,
}) {
  return SessionInfo.fromJson({
    'id': id,
    'provider': 'claude',
    'projectPath': '/work/app',
    'status': 'running',
    'createdAt': '2026-12-01T00:00:00.000Z',
    'lastActivityAt': '2026-12-01T00:00:00.000Z',
    'gitBranch': 'main',
    'lastMessage': '',
    if (inbox.isNotEmpty) 'sessionInbox': {'items': inbox, 'heldByLimit': held},
  });
}

void main() {
  late MockBridgeService bridge;
  late StreamController<List<SessionInfo>> updates;

  setUp(() {
    bridge = MockBridgeService();
    updates = StreamController<List<SessionInfo>>.broadcast();
  });

  tearDown(() async {
    bridge.dispose();
    await updates.close();
  });

  Future<void> pump(WidgetTester tester, List<SessionInfo> sessions) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: RepositoryProvider<BridgeService>.value(
          value: bridge,
          child: BlocProvider<ActiveSessionsCubit>(
            create: (_) => ActiveSessionsCubit(sessions, updates.stream),
            child: const Scaffold(
              body: Align(
                alignment: Alignment.bottomCenter,
                child: SessionInboxPanel(sessionId: 'me'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Map<String, dynamic>> sent() => [
    for (final message in bridge.sentMessages)
      jsonDecode(message.toJson()) as Map<String, dynamic>,
  ];

  test('reads the waiting messages of a session', () {
    final inbox = _session(
      'me',
      inbox: [_item('1', 'reply', 'Render', 'Saved')],
      held: true,
    ).sessionInbox!;
    expect(inbox.heldByLimit, isTrue);
    expect(inbox.items.single.senderName, 'Render');
    expect(inbox.items.single.senderSessionId, 's-1');
    expect(inbox.items.single.kind, 'reply');
    // No inbox, and one without messages, are the same.
    expect(_session('me').sessionInbox, isNull);
    expect(SessionInbox.fromJsonOrNull({'items': []}), isNull);
  });

  testWidgets('shows nothing while no message waits', (tester) async {
    await pump(tester, [_session('me'), _session('other')]);
    expect(find.byKey(const ValueKey('session_inbox_panel')), findsNothing);
  });

  testWidgets('says how many wait and why, and follows the session list', (
    tester,
  ) async {
    await pump(tester, [
      _session(
        'me',
        inbox: [
          _item('1', 'message', 'Ideas A', 'Scene 1 is ready'),
          _item('2', 'notice', 'Ideas B', 'FYI'),
        ],
      ),
    ]);
    expect(
      find.text('Messages from other sessions are waiting (2)'),
      findsOneWidget,
    );
    expect(
      find.text('They are delivered when this session is free'),
      findsOneWidget,
    );

    updates.add([
      _session(
        'me',
        inbox: [_item('2', 'notice', 'Ideas B', 'FYI')],
        held: true,
      ),
    ]);
    await tester.pump();
    expect(
      find.text('Messages from other sessions are waiting (1)'),
      findsOneWidget,
    );
    expect(
      find.textContaining('once you write in this session'),
      findsOneWidget,
    );

    updates.add([_session('me')]);
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const ValueKey('session_inbox_panel')), findsNothing);
  });

  testWidgets('lists the messages and drops one or all of them', (
    tester,
  ) async {
    await pump(tester, [
      _session(
        'me',
        inbox: [
          _item('1', 'message', 'Ideas A', 'Scene 1 is ready'),
          _item('2', 'reply', 'Render', 'Saved to out.png'),
        ],
      ),
    ]);
    await tester.tap(find.byKey(const ValueKey('session_inbox_open_button')));
    await tester.pumpAndSettle();
    expect(find.text('Message from Ideas A'), findsOneWidget);
    expect(find.text('Scene 1 is ready'), findsOneWidget);
    expect(find.text('Reply from Render'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('session_inbox_item_discard_1')),
    );
    expect(sent().last, {
      'type': 'discard_session_messages',
      'sessionId': 'me',
      'itemId': '2',
    });

    await tester.tap(
      find.byKey(const ValueKey('session_inbox_sheet_discard_all')),
    );
    await tester.pumpAndSettle();
    expect(sent().last, {
      'type': 'discard_session_messages',
      'sessionId': 'me',
    });
    // The sheet closes; the bar goes when the Bridge reports the empty inbox.
    expect(find.text('Waiting messages'), findsNothing);
  });

  testWidgets('drops everything from the bar', (tester) async {
    await pump(tester, [
      _session('me', inbox: [_item('1', 'message', 'Ideas A', 'x')]),
    ]);
    await tester.tap(
      find.byKey(const ValueKey('session_inbox_discard_all_button')),
    );
    expect(sent().single, {
      'type': 'discard_session_messages',
      'sessionId': 'me',
    });
  });
}
