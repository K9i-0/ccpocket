import 'dart:async';
import 'dart:convert';

import 'package:ccpocket/features/ai_settings/ai_settings_files_screen.dart';
import 'package:ccpocket/features/ai_settings/state/ai_settings_files_cubit.dart';
import 'package:ccpocket/features/ai_settings/state/ai_settings_files_state.dart';
import 'package:ccpocket/l10n/app_localizations.dart';
import 'package:ccpocket/l10n/app_localizations_delegates.dart';
import 'package:ccpocket/models/messages.dart';
import 'package:ccpocket/services/bridge_service.dart';
import 'package:ccpocket/services/mock_bridge_service.dart';
import 'package:ccpocket/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Records what the app sends and lets a test answer by hand.
class _Bridge extends BridgeService {
  final responses = StreamController<ServerMessage>.broadcast(sync: true);
  final connection = StreamController<BridgeConnectionState>.broadcast(
    sync: true,
  );
  final sent = <Map<String, dynamic>>[];
  bool connected = true;

  @override
  Stream<ServerMessage> get messages => responses.stream;

  @override
  Stream<BridgeConnectionState> get connectionStatus => connection.stream;

  @override
  bool get isConnected => connected;

  @override
  void send(ClientMessage message) =>
      sent.add(jsonDecode(message.toJson()) as Map<String, dynamic>);

  String get lastRequestId => sent.last['requestId'] as String;

  @override
  void dispose() {
    responses.close();
    connection.close();
    super.dispose();
  }
}

const _claude = AiSettingsRoot(
  id: 'claude',
  path: '/Users/me/.claude',
  files: ['CLAUDE.md', 'skills/review/SKILL.md'],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Bridge bridge;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    bridge = _Bridge();
  });
  tearDown(() => bridge.dispose());

  AiSettingsFilesCubit cubit({Duration? timeout}) {
    final cubit = AiSettingsFilesCubit(
      bridge: bridge,
      timeout: timeout ?? AiSettingsFilesCubit.requestTimeout,
    );
    addTearDown(cubit.close);
    return cubit;
  }

  test('ai_settings_list maps roots and drops malformed ones', () {
    final message = ServerMessage.fromJson({
      'type': 'ai_settings_list',
      'requestId': 'r1',
      'roots': [
        {
          'id': 'claude',
          'path': '/Users/me/.claude',
          'files': ['CLAUDE.md', 3, 'skills/a/SKILL.md'],
          'truncated': true,
        },
        {'id': 'codex'},
      ],
    }) as AiSettingsListMessage;
    expect(message.roots, hasLength(1));
    expect(message.roots.single.files, ['CLAUDE.md', 'skills/a/SKILL.md']);
    expect(message.roots.single.truncated, isTrue);
  });

  test('edit requests carry the kind only for AI settings', () {
    Map<String, dynamic> json(ClientMessage m) =>
        jsonDecode(m.toJson()) as Map<String, dynamic>;
    expect(
      json(
        ClientMessage.readFileForEdit(
          projectPath: '/p',
          filePath: 'a',
          requestId: 'r',
        ),
      ).containsKey('kind'),
      isFalse,
    );
    expect(
      json(
        ClientMessage.writeFile(
          projectPath: '/Users/me/.claude',
          filePath: 'CLAUDE.md',
          content: '',
          baseSha256: 's',
          requestId: 'r',
          aiSettings: true,
        ),
      )['kind'],
      'ai_settings',
    );
  });

  group('AiSettingsFilesCubit', () {
    test('loads the list answered for its request', () {
      final c = cubit();
      expect(bridge.sent.single['type'], 'list_ai_settings');
      bridge.responses.add(
        const AiSettingsListMessage(requestId: 'other', roots: [_claude]),
      );
      expect(c.state.loading, isTrue);

      bridge.responses.add(
        AiSettingsListMessage(
          requestId: bridge.lastRequestId,
          roots: const [_claude],
        ),
      );
      expect(c.state.loading, isFalse);
      expect(c.state.roots.single.files, _claude.files);
    });

    test('reports an older Bridge, a failure and a lost connection', () {
      var c = cubit();
      bridge.responses.add(
        const ErrorMessage(
          message: 'list_ai_settings',
          errorCode: 'unsupported_message',
        ),
      );
      expect(c.state.failure, AiSettingsFilesFailure.unsupported);

      c = cubit();
      bridge.responses.add(
        AiSettingsListMessage(requestId: bridge.lastRequestId, error: 'boom'),
      );
      expect(c.state.failure, AiSettingsFilesFailure.failed);
      expect(c.state.failureMessage, 'boom');

      c = cubit();
      bridge.connection.add(BridgeConnectionState.disconnected);
      expect(c.state.failure, AiSettingsFilesFailure.disconnected);
    });

    test('does not send while disconnected, and is never queued', () {
      bridge.connected = false;
      final c = cubit();
      expect(bridge.sent, isEmpty);
      expect(c.state.failure, AiSettingsFilesFailure.disconnected);

      final service = BridgeService();
      addTearDown(service.dispose);
      service.requestAiSettingsList();
      expect(service.debugQueuedMessageTypes, isEmpty);
    });

    test('times out', () async {
      final c = cubit(timeout: const Duration(milliseconds: 10));
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(c.state.failure, AiSettingsFilesFailure.timeout);
    });
  });

  group('AI settings files screen', () {
    Widget host(BridgeService service) => MaterialApp(
      theme: AppTheme.lightTheme,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: FilledButton(
              key: const ValueKey('open'),
              onPressed: () => showAiSettingsFiles(context, bridge: service),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    testWidgets('lists files and opens one as an AI settings edit', (
      tester,
    ) async {
      await tester.pumpWidget(host(bridge));
      await tester.tap(find.byKey(const ValueKey('open')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      bridge.responses.add(
        AiSettingsListMessage(
          requestId: bridge.lastRequestId,
          roots: const [_claude],
        ),
      );
      await tester.pump();

      expect(find.text('/Users/me/.claude'), findsOneWidget);
      // Folders start collapsed; the root's own files are always visible.
      expect(find.text('CLAUDE.md'), findsOneWidget);
      expect(find.text('SKILL.md'), findsNothing);
      await tester.tap(find.text('skills/review'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(
          const ValueKey('ai_settings_file_claude_skills/review/SKILL.md'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(bridge.sent.last, {
        'type': 'read_file_for_edit',
        'projectPath': '/Users/me/.claude',
        'filePath': 'skills/review/SKILL.md',
        'kind': 'ai_settings',
        'requestId': bridge.lastRequestId,
      });

      bridge.responses.add(
        FileEditContentMessage(
          requestId: bridge.lastRequestId,
          projectPath: '/Users/me/.claude',
          filePath: 'skills/review/SKILL.md',
          content: '# Review\n',
          sha256: 'sha-1',
        ),
      );
      await tester.pump();
      await tester.enterText(
        find.byKey(const ValueKey('file_editor_field')),
        '# New\n',
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('file_editor_save_button')));
      await tester.pump();
      expect(bridge.sent.last['type'], 'write_file');
      expect(bridge.sent.last['kind'], 'ai_settings');
      bridge.responses.add(
        WriteFileResultMessage(
          requestId: bridge.lastRequestId,
          projectPath: '/Users/me/.claude',
          filePath: 'skills/review/SKILL.md',
          sha256: 'sha-2',
        ),
      );
      await tester.pump();
    });

    testWidgets('asks to update an older Bridge', (tester) async {
      await tester.pumpWidget(host(bridge));
      await tester.tap(find.byKey(const ValueKey('open')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      bridge.responses.add(
        const ErrorMessage(
          message: 'list_ai_settings',
          errorCode: 'unsupported_message',
        ),
      );
      await tester.pump();
      expect(
        find.byKey(const ValueKey('ai_settings_files_error_unsupported')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('ai_settings_files_retry_button')),
        findsNothing,
      );
    });

    testWidgets('works against the mock Bridge in a wide window', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final mock = MockBridgeService();
      addTearDown(mock.dispose);
      await tester.pumpWidget(host(mock));
      await tester.tap(find.byKey(const ValueKey('open')));
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('/Users/demo/.codex'), findsOneWidget);
      expect(find.text('config.toml'), findsOneWidget);

      // Filtering shows matches from collapsed folders directly.
      await tester.enterText(
        find.byKey(const ValueKey('ai_settings_files_filter')),
        'notify',
      );
      await tester.pump();
      expect(find.text('notify.sh'), findsOneWidget);
      expect(find.text('config.toml'), findsNothing);
    });
  });
}
