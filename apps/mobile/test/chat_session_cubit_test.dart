import 'dart:async';
import 'dart:convert';

import 'package:ccpocket/features/chat_session/state/chat_session_cubit.dart';
import 'package:ccpocket/features/chat_session/state/chat_session_state.dart';
import 'package:ccpocket/features/chat_session/state/streaming_state_cubit.dart';
import 'package:ccpocket/models/messages.dart';
import 'package:ccpocket/services/bridge_service.dart';
import 'package:ccpocket/utils/request_user_input.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Minimal mock BridgeService for testing the cubit.
class MockBridgeService extends BridgeService {
  final _messageController = StreamController<ServerMessage>.broadcast();
  final _taggedController =
      StreamController<(ServerMessage, String?)>.broadcast();
  final _sessionListController =
      StreamController<List<SessionInfo>>.broadcast();
  final sentMessages = <ClientMessage>[];
  final updatedOfflineInputs = <Map<String, dynamic>>[];
  final canceledOfflineInputs = <Map<String, dynamic>>[];
  final cachedMessagesBySession = <String, List<ServerMessage>>{};
  final pendingInputMessages = <ClientMessage>[];
  final attemptedInputClientMessageIds = <String>{};
  final historySeqBySession = <String, int>{};
  Completer<void>? pendingInputRestoreGate;
  int requestSessionContextCallCount = 0;
  bool connected = true;
  bool inputDelivery = false;
  bool antigravityQueues = false;

  @override
  bool get supportsAntigravityCatalog => antigravityQueues;
  Object? inputQueueError;

  @override
  bool get supportsInputDelivery => inputDelivery;

  void emitMessage(ServerMessage msg, {String? sessionId}) {
    _taggedController.add((msg, sessionId));
    _messageController.add(msg);
  }

  void emitSessionList(List<SessionInfo> sessions) {
    _sessionListController.add(sessions);
  }

  @override
  Stream<ServerMessage> get messages => _messageController.stream;

  @override
  Stream<List<SessionInfo>> get sessionList => _sessionListController.stream;

  @override
  bool get isConnected => connected;

  @override
  Stream<ServerMessage> messagesForSession(String sessionId) {
    return _taggedController.stream
        .where((pair) => pair.$2 == null || pair.$2 == sessionId)
        .map((pair) => pair.$1);
  }

  @override
  void send(ClientMessage message) {
    sentMessages.add(message);
  }

  @override
  Future<void> queueInput(ClientMessage message) async {
    final error = inputQueueError;
    if (error != null) throw error;
    send(message);
  }

  @override
  bool inputDeliveryWasAttempted({
    required String sessionId,
    required String clientMessageId,
  }) => attemptedInputClientMessageIds.contains(clientMessageId);

  @override
  Future<List<ClientMessage>> pendingInputMessagesForSession(
    String sessionId,
  ) async {
    await pendingInputRestoreGate?.future;
    return pendingInputMessages.where((message) {
      final json = jsonDecode(message.toJson()) as Map<String, dynamic>;
      return json['sessionId'] == sessionId;
    }).toList();
  }

  @override
  Future<bool> updateOfflinePendingInput({
    required String sessionId,
    required String clientMessageId,
    required String text,
    List<Map<String, String>>? skills,
    List<Map<String, String>>? mentions,
  }) async {
    updatedOfflineInputs.add({
      'sessionId': sessionId,
      'clientMessageId': clientMessageId,
      'text': text,
      'skills': skills,
      'mentions': mentions,
    });
    return true;
  }

  @override
  Future<bool> cancelOfflinePendingInput({
    required String sessionId,
    required String clientMessageId,
  }) async {
    canceledOfflineInputs.add({
      'sessionId': sessionId,
      'clientMessageId': clientMessageId,
    });
    return true;
  }

  final interruptCalls = <({String sessionId, bool retract})>[];
  final reloadedHistories = <String>[];

  @override
  void reloadSessionHistory(String sessionId) {
    reloadedHistories.add(sessionId);
    emitMessage(const ConversationRewoundMessage(), sessionId: sessionId);
  }

  @override
  void interrupt(String sessionId, {bool retract = false}) {
    interruptCalls.add((sessionId: sessionId, retract: retract));
  }

  @override
  void stopSession(String sessionId) {
    // no-op for tests
  }

  @override
  void requestFileList(String projectPath) {
    // no-op for tests
  }

  @override
  void requestSessionList() {
    // no-op for tests
  }

  int requestSessionHistoryCallCount = 0;
  String? lastRequestedSessionId;

  @override
  void requestSessionHistory(String sessionId) {
    requestSessionHistoryCallCount++;
    lastRequestedSessionId = sessionId;
  }

  @override
  void requestSessionContext(String sessionId) {
    requestSessionContextCallCount++;
  }

  @override
  List<ServerMessage> cachedSessionMessages(String sessionId) {
    return cachedMessagesBySession[sessionId] ?? const [];
  }

  @override
  int cachedSessionHistorySeq(String sessionId) {
    return historySeqBySession[sessionId] ?? 0;
  }

  @override
  void dispose() {
    _messageController.close();
    _taggedController.close();
    _sessionListController.close();
    super.dispose();
  }
}

void main() {
  late MockBridgeService mockBridge;
  late StreamingStateCubit streamingCubit;

  setUp(() {
    mockBridge = MockBridgeService();
    streamingCubit = StreamingStateCubit();
  });

  tearDown(() {
    streamingCubit.close();
    mockBridge.dispose();
  });

  ChatSessionCubit createCubit(
    String sessionId, {
    Provider? provider,
    String? initialProjectPath,
    String? initialWorktreePath,
    String? initialGitBranch,
  }) {
    return ChatSessionCubit(
      sessionId: sessionId,
      provider: provider,
      bridge: mockBridge,
      streamingCubit: streamingCubit,
      initialProjectPath: initialProjectPath,
      initialWorktreePath: initialWorktreePath,
      initialGitBranch: initialGitBranch,
    );
  }

  group('ChatSessionCubit', () {
    test(
      'Claude SDK-internal queued ack retains its optimistic bubble',
      () async {
        mockBridge.inputDelivery = true;
        final cubit = createCubit('s1', provider: Provider.claude);
        addTearDown(cubit.close);
        mockBridge.emitMessage(
          const StatusMessage(status: ProcessStatus.idle),
          sessionId: 's1',
        );
        await pumpEventQueue();
        await cubit.sendMessage('Normal SDK input');
        final payload = jsonDecode(
          mockBridge.sentMessages.last.toJson(),
        ) as Map<String, dynamic>;
        mockBridge.emitMessage(
          InputAckMessage(
            sessionId: 's1',
            clientMessageId: payload['clientMessageId'] as String,
            queued: true,
          ),
          sessionId: 's1',
        );
        await pumpEventQueue();
        expect(
          cubit.state.entries.whereType<UserChatEntry>().single.text,
          'Normal SDK input',
        );
        expect(cubit.state.queuedInput, isNull);
      },
    );

    group('Antigravity', () {
      SystemMessage settings({String model = 'gemini-a'}) =>
          ServerMessage.fromJson({
            'type': 'system',
            'subtype': 'antigravity_settings',
            'sessionId': 's1',
            'provider': 'antigravity',
            'model': model,
            'permissionMode': 'default',
            'antigravity': {
              'model': model,
              'models': [
                {'id': 'gemini-a', 'name': 'Gemini A'},
                {'id': 'gemini-b', 'name': 'Gemini B'},
              ],
              'permissionMode': 'default',
              'permissionModes': ['default', 'acceptEdits', 'plan'],
              'authMode': 'api_key',
            },
          }) as SystemMessage;

      group('a session that is still starting', () {
        final catalog = AntigravitySettings.fromJsonOrNull({
          'model': 'gemini-a-low',
          'models': [
            {'id': 'gemini-a-low', 'name': 'Gemini A (Low)'},
            {'id': 'gemini-b-high', 'name': 'Gemini B (High)'},
          ],
          'baseModel': 'gemini-a',
          'modelOptions': [
            {
              'id': 'gemini-a',
              'name': 'Gemini A',
              'thoughtLevels': ['low'],
            },
            {
              'id': 'gemini-b',
              'name': 'Gemini B',
              'thoughtLevels': ['low', 'high'],
            },
          ],
          'thoughtLevel': 'low',
          'thoughtLevels': ['low'],
          'permissionModes': ['default', 'auto', 'plan'],
        })!;

        SessionInfo summary(String status, {bool agentAnswered = false}) =>
            SessionInfo(
              id: 's1',
              provider: 'antigravity',
              projectPath: '/repo',
              status: status,
              createdAt: '',
              lastActivityAt: '',
              permissionMode: agentAnswered ? 'default' : null,
              antigravitySettings: agentAnswered
                  ? catalog.copyWith(permissionMode: PermissionMode.defaultMode)
                  : const AntigravitySettings(),
            );

        test('the catalog shows the family and level asked for', () {
          final asked = catalog.forNewSession(
            model: 'gemini-b',
            thoughtLevel: 'high',
            permissionMode: PermissionMode.auto,
          );
          expect(asked.modelSummary, 'Gemini B · High');
          expect(asked.permissionMode, PermissionMode.auto);
          // Nothing chosen: the account's default model.
          expect(catalog.forNewSession().modelSummary, 'Gemini A · Low');
          // A level the family does not have is not shown.
          expect(
            catalog
                .forNewSession(model: 'gemini-a', thoughtLevel: 'high')
                .modelSummary,
            'Gemini A',
          );
        });

        test('keeps what was asked for until the agent answers', () async {
          final asked = catalog.forNewSession(
            model: 'gemini-b',
            thoughtLevel: 'high',
            permissionMode: PermissionMode.auto,
          );
          final cubit = ChatSessionCubit(
            sessionId: 's1',
            provider: Provider.antigravity,
            bridge: mockBridge,
            streamingCubit: streamingCubit,
            initialPermissionMode: PermissionMode.auto,
            initialAntigravitySettings: asked,
          );
          addTearDown(cubit.close);
          expect(cubit.state.antigravitySettings, asked);

          mockBridge.emitSessionList([summary('starting')]);
          await Future<void>.delayed(Duration.zero);
          expect(cubit.state.permissionMode, PermissionMode.auto);
          expect(cubit.state.antigravitySettings, asked);

          // Settings without models come before the agent has answered.
          mockBridge.emitMessage(
            ServerMessage.fromJson({
              'type': 'system',
              'subtype': 'session_created',
              'sessionId': 's1',
              'provider': 'antigravity',
              'antigravity': {
                'models': <Object>[],
                'permissionModes': ['bypassPermissions'],
              },
            }),
            sessionId: 's1',
          );
          await Future<void>.delayed(Duration.zero);
          expect(cubit.state.permissionMode, PermissionMode.auto);
          expect(cubit.state.antigravitySettings, asked);
          expect(cubit.antigravitySettingsProvisional, isTrue);

          mockBridge.emitSessionList([summary('idle', agentAnswered: true)]);
          await Future<void>.delayed(Duration.zero);
          expect(cubit.state.permissionMode, PermissionMode.defaultMode);
          expect(cubit.state.antigravitySettings?.baseModel, 'gemini-a');
        });
      });

      test('capability flags hide what Antigravity does not support', () {
        mockBridge.inputDelivery = true;
        final cubit = createCubit('s1', provider: Provider.antigravity);
        addTearDown(cubit.close);

        expect(cubit.isAntigravity, isTrue);
        expect(cubit.isClaude, isFalse);
        expect(cubit.supportsRewind, isFalse);
        expect(cubit.supportsFork, isFalse);
        expect(cubit.supportsMessageEdit, isFalse);
        expect(cubit.supportsSandboxToggle, isFalse);
        expect(cubit.supportsClaudeSessionSettings, isFalse);
        // Tokens, time and the context window are reported per turn.
        expect(cubit.showsUsageSummary, isTrue);
        expect(cubit.supportsBackgroundTaskStop, isFalse);
        expect(cubit.supportsInputDeliveryChoice, isFalse);
        expect(cubit.usesInputQueue, isFalse);
        expect(cubit.selectablePermissionModes, [
          PermissionMode.defaultMode,
          PermissionMode.acceptEdits,
          PermissionMode.plan,
        ]);
      });

      test(
        'a Bridge that queues for Antigravity enables the delivery choice',
        () {
          mockBridge.inputDelivery = true;
          mockBridge.antigravityQueues = true;
          final cubit = createCubit('s1', provider: Provider.antigravity);
          addTearDown(cubit.close);

          expect(cubit.supportsInputDeliveryChoice, isTrue);
          expect(cubit.usesInputQueue, isTrue);
        },
      );

      test('Claude sessions keep their capabilities', () {
        mockBridge.inputDelivery = true;
        final cubit = createCubit('s1', provider: Provider.claude);
        addTearDown(cubit.close);

        expect(cubit.isClaude, isTrue);
        expect(cubit.supportsRewind, isTrue);
        expect(cubit.supportsSandboxToggle, isTrue);
        expect(cubit.showsUsageSummary, isTrue);
        expect(cubit.supportsInputDeliveryChoice, isTrue);
        expect(cubit.usesInputQueue, isTrue);
        expect(cubit.selectablePermissionModes, PermissionMode.values);
      });

      test(
        'input during a running turn goes straight to the transcript',
        () async {
          // The Bridge steers the turn itself and answers queued:false.
          mockBridge.inputDelivery = true;
          final cubit = createCubit('s1', provider: Provider.antigravity);
          addTearDown(cubit.close);
          await pumpEventQueue();
          mockBridge.emitMessage(
            const StatusMessage(status: ProcessStatus.running),
            sessionId: 's1',
          );
          await pumpEventQueue();

          await cubit.sendMessage('Also check the tests');
          final payload = jsonDecode(
            mockBridge.sentMessages.last.toJson(),
          ) as Map<String, dynamic>;
          expect(payload['type'], 'input');
          expect(payload.containsKey('delivery'), isFalse);
          expect(cubit.state.queuedInput, isNull);
          expect(
            cubit.state.entries.whereType<UserChatEntry>().single.status,
            MessageStatus.sending,
          );

          mockBridge.emitMessage(
            InputAckMessage(
              sessionId: 's1',
              clientMessageId: payload['clientMessageId'] as String,
              queued: false,
            ),
            sessionId: 's1',
          );
          await pumpEventQueue();

          final entry = cubit.state.entries.whereType<UserChatEntry>().single;
          expect(entry.text, 'Also check the tests');
          expect(entry.status, MessageStatus.sent);
          expect(cubit.state.queuedInput, isNull);
        },
      );

      test('settings from the Bridge replace model and mode', () async {
        final cubit = createCubit('s1', provider: Provider.antigravity);
        addTearDown(cubit.close);
        await pumpEventQueue();

        mockBridge.emitMessage(settings(), sessionId: 's1');
        await pumpEventQueue();
        expect(cubit.state.antigravitySettings?.model, 'gemini-a');
        expect(cubit.state.permissionMode, PermissionMode.defaultMode);
        // The Bridge session id is not the conversation id.
        expect(cubit.state.claudeSessionId, isNull);

        cubit.setAntigravityModel('gemini-b');
        expect(cubit.state.antigravitySettings?.model, 'gemini-b');
        expect(jsonDecode(mockBridge.sentMessages.last.toJson()), {
          'type': 'set_antigravity_model',
          'sessionId': 's1',
          'model': 'gemini-b',
        });

        // Rejected: error first, then the unchanged settings.
        mockBridge.emitMessage(
          const ErrorMessage(
            message: 'Failed to switch model',
            errorCode: 'set_antigravity_model_rejected',
          ),
          sessionId: 's1',
        );
        mockBridge.emitMessage(settings(), sessionId: 's1');
        await pumpEventQueue();
        expect(cubit.state.antigravitySettings?.model, 'gemini-a');
      });

      test('model family and thinking level go out as settings', () async {
        final cubit = createCubit('s1', provider: Provider.antigravity);
        addTearDown(cubit.close);
        await pumpEventQueue();
        mockBridge.emitMessage(
          ServerMessage.fromJson({
            'type': 'system',
            'subtype': 'antigravity_settings',
            'sessionId': 's1',
            'provider': 'antigravity',
            'antigravity': {
              'model': 'flash-high',
              'models': [
                {'id': 'flash-high', 'name': 'Flash (High)'},
              ],
              'baseModel': 'flash',
              'modelOptions': [
                {
                  'id': 'flash',
                  'name': 'Flash',
                  'thoughtLevels': ['high', 'low'],
                },
                {
                  'id': 'pro',
                  'name': 'Pro',
                  'thoughtLevels': ['high'],
                },
              ],
              'thoughtLevel': 'low',
              'thoughtLevels': ['low', 'high'],
              'permissionModes': ['default'],
            },
          }),
          sessionId: 's1',
        );
        await pumpEventQueue();
        mockBridge.sentMessages.clear();

        // Nothing to change, or a family the account does not have.
        cubit.setAntigravitySettings(model: 'flash', thoughtLevel: 'low');
        cubit.setAntigravitySettings(model: 'unknown');
        expect(mockBridge.sentMessages, isEmpty);

        cubit.setAntigravitySettings(thoughtLevel: 'high');
        expect(jsonDecode(mockBridge.sentMessages.last.toJson()), {
          'type': 'set_antigravity_settings',
          'sessionId': 's1',
          'thoughtLevel': 'high',
        });
        expect(cubit.state.antigravitySettings?.thoughtLevel, 'high');

        cubit.setAntigravitySettings(model: 'pro');
        expect(jsonDecode(mockBridge.sentMessages.last.toJson()), {
          'type': 'set_antigravity_settings',
          'sessionId': 's1',
          'model': 'pro',
        });
        // Shown at once, with the levels of the chosen family.
        expect(cubit.state.antigravitySettings?.baseModel, 'pro');
        expect(cubit.state.antigravitySettings?.thoughtLevels, ['high']);
      });

      test(
        'a stale summary does not undo an unconfirmed model switch',
        () async {
          final cubit = createCubit('s1', provider: Provider.antigravity);
          addTearDown(cubit.close);
          await pumpEventQueue();
          SessionInfo summary(String model) => SessionInfo.fromJson({
            'id': 's1',
            'provider': 'antigravity',
            'projectPath': '/tmp/project',
            'status': 'idle',
            'antigravitySettings': {
              'model': model,
              'models': [
                {'id': 'gemini-a', 'name': 'Gemini A'},
                {'id': 'gemini-b', 'name': 'Gemini B'},
              ],
              'permissionMode': 'default',
              'permissionModes': ['default'],
              'authMode': 'login',
            },
          });
          mockBridge.emitSessionList([summary('gemini-a')]);
          await pumpEventQueue();

          cubit.setAntigravityModel('gemini-b');
          // Any session update republishes the list with the old model.
          mockBridge.emitSessionList([summary('gemini-a')]);
          await pumpEventQueue();
          expect(cubit.state.antigravitySettings?.model, 'gemini-b');

          // The Bridge confirms through a summary; later ones win again.
          mockBridge.emitSessionList([summary('gemini-b')]);
          mockBridge.emitSessionList([summary('gemini-a')]);
          await pumpEventQueue();
          expect(cubit.state.antigravitySettings?.model, 'gemini-a');
        },
      );

      test('an approval cleared by a running summary comes back', () async {
        final cubit = createCubit('s1', provider: Provider.antigravity);
        addTearDown(cubit.close);
        await pumpEventQueue();
        SessionInfo summary(String status) => SessionInfo.fromJson({
          'id': 's1',
          'provider': 'antigravity',
          'projectPath': '/tmp/project',
          'status': status,
        });

        mockBridge.emitMessage(
          const PermissionRequestMessage(
            toolUseId: 'tool-1',
            toolName: 'Bash',
            input: {'command': 'ls'},
          ),
          sessionId: 's1',
        );
        await pumpEventQueue();
        expect(cubit.state.approval, isA<ApprovalPermission>());

        // A summary built before the Bridge switched to waiting_approval.
        mockBridge.emitSessionList([summary('running')]);
        await pumpEventQueue();
        expect(cubit.state.approval, isA<ApprovalNone>());

        mockBridge.emitMessage(
          const StatusMessage(status: ProcessStatus.waitingApproval),
          sessionId: 's1',
        );
        await pumpEventQueue();
        expect(cubit.state.approval, isA<ApprovalPermission>());
      });

      test('a history reload keeps settings newer than the context', () async {
        final cubit = createCubit('s1', provider: Provider.antigravity);
        addTearDown(cubit.close);
        await pumpEventQueue();
        final context = SessionInfo.fromJson({
          'id': 's1',
          'provider': 'antigravity',
          'projectPath': '/tmp/project',
          'status': 'idle',
          'permissionMode': 'default',
          'antigravitySettings': {
            'model': 'gemini-a',
            'models': [
              {'id': 'gemini-a', 'name': 'Gemini A'},
              {'id': 'gemini-b', 'name': 'Gemini B'},
            ],
            'permissionMode': 'default',
            'permissionModes': ['default', 'acceptEdits', 'plan'],
            'authMode': 'api_key',
          },
        });
        mockBridge.emitMessage(
          SessionContextMessage(sessionId: 's1', context: context),
          sessionId: 's1',
        );
        await pumpEventQueue();
        expect(cubit.state.antigravitySettings?.model, 'gemini-a');

        mockBridge.emitMessage(settings(model: 'gemini-b'), sessionId: 's1');
        mockBridge.emitMessage(
          const HistoryMessage(messages: []),
          sessionId: 's1',
        );
        await pumpEventQueue();

        expect(cubit.state.antigravitySettings?.model, 'gemini-b');
      });

      test('ignores a model the Bridge did not list and bypass mode', () async {
        final cubit = createCubit('s1', provider: Provider.antigravity);
        addTearDown(cubit.close);
        await pumpEventQueue();
        mockBridge.emitMessage(settings(), sessionId: 's1');
        await pumpEventQueue();
        mockBridge.sentMessages.clear();

        cubit.setAntigravityModel('not-listed');
        cubit.setPermissionMode(PermissionMode.bypassPermissions);

        expect(mockBridge.sentMessages, isEmpty);
        expect(cubit.state.permissionMode, PermissionMode.defaultMode);
      });

      test('does not write Claude per-session settings', () async {
        SharedPreferences.setMockInitialValues({});
        final cubit = createCubit('s1', provider: Provider.antigravity);
        addTearDown(cubit.close);
        await pumpEventQueue();
        mockBridge.emitMessage(
          ServerMessage.fromJson({
            'type': 'system',
            'subtype': 'init',
            'sessionId': 'conv-1',
            'provider': 'antigravity',
            'permissionMode': 'default',
          }),
          sessionId: 's1',
        );
        await pumpEventQueue();
        expect(cubit.state.claudeSessionId, 'conv-1');

        cubit.setPermissionMode(PermissionMode.plan);
        await pumpEventQueue();

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('claude_session_settings_conv-1'), isNull);
      });
    });

    for (final provider in [Provider.claude, Provider.codex]) {
      test(
        '$provider idle input moves into usage-limit queue and is echoed once',
        () async {
          mockBridge.inputDelivery = true;
          final cubit = createCubit('s1', provider: provider);
          addTearDown(cubit.close);
          await pumpEventQueue();
          mockBridge.emitMessage(
            const StatusMessage(status: ProcessStatus.idle),
            sessionId: 's1',
          );
          await pumpEventQueue();
          await cubit.sendMessage('After limit', delivery: InputDelivery.steer);
          final payload = jsonDecode(
            mockBridge.sentMessages.last.toJson(),
          ) as Map<String, dynamic>;
          final clientId = payload['clientMessageId'] as String;
          expect(cubit.state.entries.whereType<UserChatEntry>(), hasLength(1));
          mockBridge.emitMessage(
            ConversationQueueMessage(
              sessionId: 's1',
              limit: 1,
              items: [
                QueuedInputItem(
                  itemId: 'limit-1',
                  clientMessageId: clientId,
                  waitingForUsageLimit: true,
                  text: 'After limit',
                  createdAt: '2026-11-03T00:00:00Z',
                  retryAt: '2026-11-03T02:40:00Z',
                ),
              ],
            ),
            sessionId: 's1',
          );
          mockBridge.emitMessage(
            InputAckMessage(
              sessionId: 's1',
              clientMessageId: clientId,
              queued: true,
            ),
            sessionId: 's1',
          );
          await pumpEventQueue();
          expect(cubit.state.entries.whereType<UserChatEntry>(), isEmpty);
          expect(cubit.state.queuedInput?.retryAt, '2026-11-03T02:40:00Z');
          mockBridge.emitMessage(
            const ConversationQueueMessage(
              sessionId: 's1',
              limit: 1,
              items: [],
            ),
            sessionId: 's1',
          );
          mockBridge.emitMessage(
            UserInputMessage(text: 'After limit', clientMessageId: clientId),
            sessionId: 's1',
          );
          await pumpEventQueue();
          expect(cubit.state.queuedInput, isNull);
          expect(cubit.state.entries.whereType<UserChatEntry>(), hasLength(1));
        },
      );
    }

    test('initial state is default ChatSessionState', () {
      final cubit = createCubit('test-session');
      addTearDown(cubit.close);

      expect(cubit.state.status, ProcessStatus.starting);
      expect(cubit.state.entries, isEmpty);
      expect(cubit.state.approval, isA<ApprovalNone>());
      expect(cubit.state.totalCost, 0.0);
    });

    test('interrupt forwards the retract request to the bridge', () {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);

      cubit.interrupt();
      cubit.interrupt(retract: true);

      expect(mockBridge.interruptCalls, [
        (sessionId: 's1', retract: false),
        (sessionId: 's1', retract: true),
      ]);
    });

    test(
      'input_retracted is surfaced for the composer, not the chat',
      () async {
        final cubit = createCubit('s1');
        addTearDown(cubit.close);
        await Future.microtask(() {});
        final retracted = <String>[];
        final sub = cubit.retractedInputs.listen(retracted.add);
        addTearDown(sub.cancel);
        final entriesBefore = cubit.state.entries.length;

        mockBridge.emitMessage(
          ServerMessage.fromJson({'type': 'input_retracted', 'text': 'tpyo'}),
          sessionId: 's1',
        );
        await pumpEventQueue();

        expect(retracted, ['tpyo']);
        expect(cubit.state.entries.length, entriesBefore);
      },
    );

    group('editMessage', () {
      Future<ChatSessionCubit> seeded() async {
        final cubit = createCubit('s1');
        await Future.microtask(() {});
        mockBridge.emitMessage(
          const HistoryMessage(
            messages: [
              UserInputMessage(text: 'one', userMessageUuid: 'u1'),
              UserInputMessage(text: 'two', userMessageUuid: 'u2'),
              UserInputMessage(text: 'three', userMessageUuid: 'u3'),
            ],
          ),
          sessionId: 's1',
        );
        await pumpEventQueue();
        return cubit;
      }

      List<String> userTexts(ChatSessionCubit cubit) => cubit.state.entries
          .whereType<UserChatEntry>()
          .map((e) => e.text)
          .toList();

      test('drops later turns and sends edit_message', () async {
        final cubit = await seeded();
        addTearDown(cubit.close);
        final two = cubit.state.entries.whereType<UserChatEntry>().firstWhere(
          (e) => e.text == 'two',
        );

        cubit.editMessage(two, '  TWO  ');

        expect(userTexts(cubit), ['one', 'TWO']);
        final edit = cubit.state.entries.whereType<UserChatEntry>().last;
        expect(edit.status, MessageStatus.sending);
        final sent = jsonDecode(mockBridge.sentMessages.last.toJson());
        expect(sent, {
          'type': 'edit_message',
          'sessionId': 's1',
          'targetUuid': 'u2',
          'text': 'TWO',
          'clientMessageId': edit.clientMessageId,
        });
      });

      test(
        'a rewind keeps only the pending edit until history returns',
        () async {
          final cubit = await seeded();
          addTearDown(cubit.close);
          final two = cubit.state.entries.whereType<UserChatEntry>().firstWhere(
            (e) => e.text == 'two',
          );
          cubit.editMessage(two, 'TWO');

          mockBridge.emitMessage(
            const ConversationRewoundMessage(),
            sessionId: 's1',
          );
          await pumpEventQueue();

          expect(userTexts(cubit), ['TWO']);
        },
      );

      test('a Codex edit shows the resent prompt and its answer', () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        await Future.microtask(() {});
        mockBridge.emitMessage(
          ServerMessage.fromJson({
            'type': 'history',
            'messages': [
              {
                'type': 'user_input',
                'text': 'one',
                'userMessageUuid': 'codex:user-turn:1',
              },
              {
                'type': 'user_input',
                'text': 'two',
                'userMessageUuid': 'codex:user-turn:2',
              },
            ],
          }),
          sessionId: 's1',
        );
        mockBridge.emitMessage(
          const StatusMessage(status: ProcessStatus.idle),
          sessionId: 's1',
        );
        await pumpEventQueue();
        final two = cubit.state.entries.whereType<UserChatEntry>().last;
        cubit.editMessage(two, 'THIRD');
        final cid = cubit.state.entries
            .whereType<UserChatEntry>()
            .last
            .clientMessageId!;

        final echo = {
          'type': 'user_input',
          'text': 'THIRD',
          'userMessageUuid': 'codex:user-turn:2',
          'clientMessageId': cid,
        };
        for (final json in [
          {'type': 'conversation_rewound'},
          echo,
          {'type': 'input_ack', 'clientMessageId': cid, 'acceptedSeq': 44},
          {'type': 'status', 'status': 'running'},
          {
            'type': 'history',
            'messages': [
              {
                'type': 'user_input',
                'text': 'one',
                'userMessageUuid': 'codex:user-turn:1',
              },
              echo,
              {'type': 'status', 'status': 'running'},
            ],
          },
          echo,
          {
            'type': 'assistant',
            'message': {
              'id': 'm3',
              'role': 'assistant',
              'content': [
                {'type': 'text', 'text': 'THIRD'},
              ],
              'model': 'x',
            },
            'messageUuid': 'm3',
          },
          {'type': 'result', 'subtype': 'success'},
          {'type': 'status', 'status': 'idle'},
        ]) {
          mockBridge.emitMessage(ServerMessage.fromJson(json), sessionId: 's1');
          await pumpEventQueue();
        }

        final users = cubit.state.entries.whereType<UserChatEntry>().toList();
        expect(users.map((e) => e.text), ['one', 'THIRD']);
        expect(users.last.status, MessageStatus.sent);
        expect(
          cubit.state.entries.whereType<ServerChatEntry>().any(
            (e) => e.message is AssistantServerMessage,
          ),
          isTrue,
        );
      });

      test('a retract clears the stale prompt', () async {
        final cubit = await seeded();
        addTearDown(cubit.close);

        mockBridge.emitMessage(
          const ConversationRewoundMessage(),
          sessionId: 's1',
        );
        await pumpEventQueue();

        expect(cubit.state.entries, isEmpty);
      });

      test('a failed edit reloads the conversation', () async {
        final cubit = await seeded();
        addTearDown(cubit.close);
        final two = cubit.state.entries.whereType<UserChatEntry>().firstWhere(
          (e) => e.text == 'two',
        );
        cubit.editMessage(two, 'TWO');

        mockBridge.emitMessage(
          const ErrorMessage(
            message: 'Cannot edit',
            errorCode: 'edit_message_failed',
          ),
          sessionId: 's1',
        );
        await pumpEventQueue();

        expect(mockBridge.reloadedHistories, ['s1']);
        expect(
          cubit.state.entries.whereType<UserChatEntry>().where(
            (e) => e.status == MessageStatus.sending,
          ),
          isEmpty,
        );
      });
    });

    test('status message updates state.status', () async {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});

      mockBridge.emitMessage(
        const StatusMessage(status: ProcessStatus.running),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      expect(cubit.state.status, ProcessStatus.running);
    });

    test(
      'initial project path is available before bridge metadata arrives',
      () {
        final cubit = createCubit(
          's1',
          initialProjectPath: '/Users/me/Workspace/ccpocket',
        );
        addTearDown(cubit.close);

        expect(cubit.state.projectPath, '/Users/me/Workspace/ccpocket');
      },
    );

    test('system message updates project path metadata', () async {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});

      mockBridge.emitMessage(
        const SystemMessage(
          subtype: 'session_created',
          projectPath: '/Users/me/Workspace/ccpocket',
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      expect(cubit.state.projectPath, '/Users/me/Workspace/ccpocket');
    });

    for (final status in ['running', 'idle']) {
      test(
        'session context preserves an optional history question while $status',
        () async {
          final cubit = createCubit('s1', provider: Provider.codex);
          addTearDown(cubit.close);
          await Future.microtask(() {});
          final context = SessionContextMessage(
            sessionId: 's1',
            context: SessionInfo(
              id: 's1',
              provider: 'codex',
              projectPath: '/tmp',
              status: status,
              createdAt: '',
              lastActivityAt: '',
            ),
          );
          mockBridge.emitMessage(context, sessionId: 's1');
          await Future.microtask(() {});
          mockBridge.emitMessage(
            HistoryMessage(
              messages: [
                const PermissionRequestMessage(
                  toolUseId: 'optional',
                  toolName: 'AskUserQuestion',
                  input: {
                    'isBlocking': false,
                    'questions': [
                      {'id': 'q', 'question': 'Choose', 'options': []},
                    ],
                  },
                ),
                if (status == 'idle') const ResultMessage(subtype: 'success'),
                StatusMessage(status: ProcessStatus.fromString(status)),
              ],
            ),
            sessionId: 's1',
          );
          await Future.microtask(() {});
          expect(cubit.state.approval, isA<ApprovalAskUser>());
          mockBridge.emitMessage(context, sessionId: 's1');
          await Future.microtask(() {});
          expect(cubit.state.approval, isA<ApprovalAskUser>());
          cubit.answer('optional', 'yes');
          mockBridge.emitMessage(context, sessionId: 's1');
          await Future.microtask(() {});
          expect(cubit.state.approval, isA<ApprovalNone>());
          expect(cubit.state.status, ProcessStatus.fromString(status));
        },
      );
    }

    test('queues optional Codex questions in arrival order', () async {
      final cubit = createCubit('s1', provider: Provider.codex);
      addTearDown(cubit.close);
      await Future.microtask(() {});

      const first = PermissionRequestMessage(
        toolUseId: 'ask-first',
        toolName: 'AskUserQuestion',
        input: {
          'isBlocking': false,
          'questions': [
            {'id': 'first', 'question': 'First?', 'options': []},
          ],
        },
      );
      const second = PermissionRequestMessage(
        toolUseId: 'ask-second',
        toolName: 'AskUserQuestion',
        input: {
          'isBlocking': false,
          'questions': [
            {'id': 'second', 'question': 'Second?', 'options': []},
          ],
        },
      );

      mockBridge.emitMessage(first, sessionId: 's1');
      mockBridge.emitMessage(second, sessionId: 's1');
      await pumpEventQueue();

      expect(cubit.state.approval, isA<ApprovalAskUser>());
      expect((cubit.state.approval as ApprovalAskUser).toolUseId, 'ask-first');

      // The answer may arrive from the session-list card rather than this chat.
      mockBridge.emitMessage(
        const ToolResultMessage(
          toolUseId: 'ask-first',
          content: 'Answered',
          permissionOutcome: PermissionOutcome.answered,
        ),
        sessionId: 's1',
      );
      await pumpEventQueue();

      expect(cubit.state.approval, isA<ApprovalAskUser>());
      expect((cubit.state.approval as ApprovalAskUser).toolUseId, 'ask-second');
    });

    test('queues approvals and questions in one arrival order', () async {
      final cubit = createCubit('s1', provider: Provider.codex);
      addTearDown(cubit.close);
      await Future.microtask(() {});

      mockBridge.emitMessage(
        const PermissionRequestMessage(
          toolUseId: 'approval-first',
          toolName: 'Bash',
          input: {'command': 'git status'},
        ),
        sessionId: 's1',
      );
      mockBridge.emitMessage(
        const PermissionRequestMessage(
          toolUseId: 'question-second',
          toolName: 'AskUserQuestion',
          input: {
            'isBlocking': false,
            'questions': [
              {'id': 'choice', 'question': 'Choose?', 'options': []},
            ],
          },
        ),
        sessionId: 's1',
      );
      await pumpEventQueue();

      expect(cubit.state.approval, isA<ApprovalPermission>());
      expect(
        (cubit.state.approval as ApprovalPermission).toolUseId,
        'approval-first',
      );

      mockBridge.emitMessage(
        const ToolResultMessage(
          toolUseId: 'approval-first',
          content: 'Approved',
          permissionOutcome: PermissionOutcome.approved,
        ),
        sessionId: 's1',
      );
      await pumpEventQueue();

      expect(cubit.state.approval, isA<ApprovalAskUser>());
      expect(
        (cubit.state.approval as ApprovalAskUser).toolUseId,
        'question-second',
      );
    });

    test(
      'restores the oldest unanswered optional question from history',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        await Future.microtask(() {});

        mockBridge.emitMessage(
          HistoryMessage(
            messages: [
              const AssistantServerMessage(
                message: AssistantMessage(
                  id: 'assistant-first',
                  role: 'assistant',
                  model: 'codex',
                  content: [
                    ToolUseContent(
                      id: 'ask-first',
                      name: 'AskUserQuestion',
                      input: {
                        'questions': [
                          {'id': 'first', 'question': 'First?', 'options': []},
                        ],
                      },
                    ),
                  ],
                ),
              ),
              const PermissionRequestMessage(
                toolUseId: 'ask-first',
                toolName: 'AskUserQuestion',
                input: {
                  'isBlocking': false,
                  'questions': [
                    {'id': 'first', 'question': 'First?', 'options': []},
                  ],
                },
              ),
              const AssistantServerMessage(
                message: AssistantMessage(
                  id: 'assistant-second',
                  role: 'assistant',
                  model: 'codex',
                  content: [
                    ToolUseContent(
                      id: 'ask-second',
                      name: 'AskUserQuestion',
                      input: {
                        'questions': [
                          {
                            'id': 'second',
                            'question': 'Second?',
                            'options': [],
                          },
                        ],
                      },
                    ),
                  ],
                ),
              ),
              const PermissionRequestMessage(
                toolUseId: 'ask-second',
                toolName: 'AskUserQuestion',
                input: {
                  'isBlocking': false,
                  'questions': [
                    {'id': 'second', 'question': 'Second?', 'options': []},
                  ],
                },
              ),
              const ResultMessage(subtype: 'success'),
              const StatusMessage(status: ProcessStatus.idle),
            ],
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        expect(cubit.state.approval, isA<ApprovalAskUser>());
        expect(
          (cubit.state.approval as ApprovalAskUser).toolUseId,
          'ask-first',
        );
      },
    );

    test(
      'restores an idle non-blocking question after an ineligible stale action',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        await Future.microtask(() {});

        mockBridge.emitMessage(
          HistoryMessage(
            messages: [
              const PermissionRequestMessage(
                toolUseId: 'stale-approval',
                toolName: 'Bash',
                input: {'command': 'git status'},
              ),
              const PermissionRequestMessage(
                toolUseId: 'optional-question',
                toolName: 'AskUserQuestion',
                input: {
                  'isBlocking': false,
                  'questions': [
                    {'id': 'choice', 'question': 'Choose?', 'options': []},
                  ],
                },
              ),
              const StatusMessage(status: ProcessStatus.idle),
            ],
          ),
          sessionId: 's1',
        );
        await pumpEventQueue();

        expect(cubit.state.approval, isA<ApprovalAskUser>());
        expect(
          (cubit.state.approval as ApprovalAskUser).toolUseId,
          'optional-question',
        );
        cubit.answer('optional-question', 'A');
        expect(cubit.state.approval, isA<ApprovalNone>());
      },
    );

    test(
      'session context restores a pending AskUserQuestion as a question',
      () async {
        final cubit = createCubit('s1', provider: Provider.claude);
        addTearDown(cubit.close);
        await Future.microtask(() {});

        mockBridge.emitMessage(
          SessionContextMessage(
            sessionId: 's1',
            context: SessionInfo(
              id: 's1',
              provider: 'claude',
              projectPath: '/repo',
              status: 'waiting_approval',
              createdAt: '',
              lastActivityAt: '',
              pendingPermission: const PermissionRequestMessage(
                toolUseId: 'ask-1',
                toolName: 'AskUserQuestion',
                input: {
                  'questions': [
                    {
                      'id': 'framework',
                      'header': 'Framework',
                      'question': 'Which framework should we use?',
                      'options': [
                        {'label': 'React', 'description': 'UI library'},
                        {
                          'label': 'Vue',
                          'description': 'Progressive framework',
                        },
                      ],
                      'multiSelect': false,
                    },
                  ],
                },
              ),
            ),
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        expect(cubit.state.approval, isA<ApprovalAskUser>());
        final approval = cubit.state.approval as ApprovalAskUser;
        expect(approval.toolUseId, 'ask-1');
        expect(
          requestUserInputQuestionText(approval.input),
          'Which framework should we use?',
        );
      },
    );

    test(
      'session-list snapshot keeps a live Claude question in question UI',
      () async {
        final cubit = createCubit('s1', provider: Provider.claude);
        addTearDown(cubit.close);
        await Future.microtask(() {});

        const questionInput = {
          'questions': [
            {
              'id': 'framework',
              'header': 'Framework',
              'question': 'Which framework should we use?',
              'options': [
                {'label': 'React', 'description': 'UI library'},
                {'label': 'Vue', 'description': 'Progressive framework'},
              ],
              'multiSelect': false,
            },
          ],
        };
        const request = PermissionRequestMessage(
          toolUseId: 'ask-1',
          toolName: 'AskUserQuestion',
          input: questionInput,
        );

        mockBridge.emitMessage(request, sessionId: 's1');
        mockBridge.emitMessage(
          const StatusMessage(status: ProcessStatus.waitingApproval),
          sessionId: 's1',
        );
        await Future.microtask(() {});
        expect(cubit.state.approval, isA<ApprovalAskUser>());

        mockBridge.emitSessionList([
          const SessionInfo(
            id: 's1',
            provider: 'claude',
            projectPath: '/repo',
            status: 'waiting_approval',
            createdAt: '',
            lastActivityAt: '',
            pendingPermission: request,
          ),
        ]);
        await pumpEventQueue();

        expect(cubit.state.approval, isA<ApprovalAskUser>());
        expect((cubit.state.approval as ApprovalAskUser).toolUseId, 'ask-1');
      },
    );

    test('canonical session context hydrates all screen metadata', () async {
      final cubit = createCubit('s1', provider: Provider.codex);
      addTearDown(cubit.close);
      await Future.microtask(() {});

      mockBridge.emitMessage(
        SessionContextMessage(
          sessionId: 's1',
          context: SessionInfo(
            id: 's1',
            provider: 'codex',
            projectPath: '/repo',
            claudeSessionId: 'thread-1',
            status: 'waiting_approval',
            createdAt: '',
            lastActivityAt: '',
            gitBranch: 'main',
            worktreePath: '/repo-worktree',
            worktreeBranch: 'feature/context',
            permissionMode: 'plan',
            executionMode: 'fullAccess',
            planMode: true,
            codexApprovalPolicy: 'never',
            codexApprovalsReviewer: 'auto_review',
            codexPermissionsMode: 'autoReview',
            codexSandboxMode: 'danger-full-access',
            codexModel: 'gpt-5.5',
            codexModelReasoningEffort: 'high',
            codexServiceTier: 'priority',
            pendingPermission: const PermissionRequestMessage(
              toolUseId: 'tool-1',
              toolName: 'Bash',
              input: {'command': 'git status'},
            ),
          ),
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      expect(mockBridge.requestSessionContextCallCount, 1);
      expect(cubit.state.sessionContextLoaded, isTrue);
      expect(cubit.state.projectPath, '/repo');
      expect(cubit.state.worktreePath, '/repo-worktree');
      expect(cubit.state.gitBranch, 'feature/context');
      expect(cubit.state.status, ProcessStatus.waitingApproval);
      expect(cubit.state.permissionMode, PermissionMode.plan);
      expect(cubit.state.executionMode, ExecutionMode.fullAccess);
      expect(cubit.state.planMode, isTrue);
      expect(cubit.state.sandboxMode, SandboxMode.off);
      expect(cubit.state.codexApprovalPolicy, CodexApprovalPolicy.never);
      expect(cubit.state.codexApprovalsReviewer, 'auto_review');
      expect(cubit.state.codexPermissionsMode, CodexPermissionsMode.autoReview);
      expect(cubit.state.codexModel, 'gpt-5.5');
      expect(cubit.state.codexModelReasoningEffort, ReasoningEffort.high);
      expect(cubit.state.codexSpeed, CodexSpeed.fast);
      expect(cubit.state.approval, isA<ApprovalPermission>());
    });

    test('partial session context preserves the current Codex speed', () async {
      final cubit = createCubit('s1', provider: Provider.codex);
      addTearDown(cubit.close);
      await Future.microtask(() {});

      cubit.setCodexSpeed(CodexSpeed.fast);
      mockBridge.emitMessage(
        const SystemMessage(
          subtype: 'set_codex_speed',
          provider: 'codex',
          serviceTier: 'fast',
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});
      mockBridge.emitMessage(
        SessionContextMessage(
          sessionId: 's1',
          context: const SessionInfo(
            id: 's1',
            provider: 'codex',
            projectPath: '/repo',
            status: 'idle',
            createdAt: '',
            lastActivityAt: '',
          ),
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      expect(cubit.state.codexSpeed, CodexSpeed.fast);
    });

    test('canonical context clears stale route worktree metadata', () async {
      final cubit = createCubit(
        's1',
        provider: Provider.claude,
        initialProjectPath: '/old/repo',
        initialWorktreePath: '/old/worktree',
        initialGitBranch: 'old-branch',
      );
      addTearDown(cubit.close);

      mockBridge.emitMessage(
        SessionContextMessage(
          sessionId: 's1',
          context: const SessionInfo(
            id: 's1',
            provider: 'claude',
            projectPath: '/current/repo',
            status: 'idle',
            createdAt: '',
            lastActivityAt: '',
            permissionMode: 'default',
          ),
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      expect(cubit.state.projectPath, '/current/repo');
      expect(cubit.state.worktreePath, isNull);
      expect(cubit.state.gitBranch, isNull);
    });

    test('cached history does not expose modes before context loads', () async {
      mockBridge.cachedMessagesBySession['s1'] = const [
        SystemMessage(
          subtype: 'set_permission_mode',
          permissionMode: 'plan',
          planMode: true,
        ),
      ];

      final cubit = createCubit('s1', provider: Provider.claude);
      addTearDown(cubit.close);

      expect(cubit.state.permissionMode, PermissionMode.defaultMode);
      expect(cubit.state.sessionContextLoaded, isFalse);

      mockBridge.emitMessage(
        SessionContextMessage(
          sessionId: 's1',
          context: const SessionInfo(
            id: 's1',
            provider: 'claude',
            projectPath: '/repo',
            status: 'idle',
            createdAt: '',
            lastActivityAt: '',
            permissionMode: 'default',
          ),
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      expect(cubit.state.sessionContextLoaded, isTrue);
      expect(cubit.state.permissionMode, PermissionMode.defaultMode);
    });

    test('history cannot overwrite newer canonical session context', () async {
      final cubit = createCubit('s1', provider: Provider.claude);
      addTearDown(cubit.close);
      await Future.microtask(() {});

      mockBridge.emitMessage(
        SessionContextMessage(
          sessionId: 's1',
          context: const SessionInfo(
            id: 's1',
            provider: 'claude',
            projectPath: '/repo',
            status: 'running',
            createdAt: '',
            lastActivityAt: '',
            permissionMode: 'plan',
            sandboxEnabled: true,
          ),
        ),
        sessionId: 's1',
      );
      mockBridge.emitMessage(
        const HistoryMessage(
          messages: [
            SystemMessage(
              subtype: 'session_created',
              projectPath: '/old-repo',
              permissionMode: 'default',
              sandboxMode: 'off',
            ),
            StatusMessage(status: ProcessStatus.idle),
          ],
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      expect(cubit.state.projectPath, '/repo');
      expect(cubit.state.status, ProcessStatus.running);
      expect(cubit.state.permissionMode, PermissionMode.plan);
      expect(cubit.state.sandboxMode, SandboxMode.on);
    });

    test('session list hydrates context for older bridge fallback', () async {
      final cubit = createCubit('s1', provider: Provider.claude);
      addTearDown(cubit.close);

      mockBridge.emitSessionList(const [
        SessionInfo(
          id: 's1',
          provider: 'claude',
          projectPath: '/legacy-repo',
          status: 'idle',
          createdAt: '',
          lastActivityAt: '',
          permissionMode: 'acceptEdits',
          sandboxEnabled: false,
        ),
      ]);
      await Future.microtask(() {});

      expect(cubit.state.sessionContextLoaded, isTrue);
      expect(cubit.state.projectPath, '/legacy-repo');
      expect(cubit.state.permissionMode, PermissionMode.acceptEdits);
      expect(cubit.state.sandboxMode, SandboxMode.off);
    });

    test('history message restores project path metadata', () async {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});

      mockBridge.emitMessage(
        const HistoryMessage(
          messages: [
            SystemMessage(
              subtype: 'session_created',
              projectPath: '/Users/me/Workspace/ccpocket',
            ),
            StatusMessage(status: ProcessStatus.idle),
          ],
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      expect(cubit.state.projectPath, '/Users/me/Workspace/ccpocket');
    });

    test(
      'codex explicit execution mode wins over legacy permission mode',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        await Future.microtask(() {});

        mockBridge.emitMessage(
          const SystemMessage(
            subtype: 'set_permission_mode',
            provider: 'codex',
            permissionMode: 'acceptEdits',
            executionMode: 'default',
            planMode: false,
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        expect(cubit.state.executionMode, ExecutionMode.defaultMode);
        expect(cubit.state.planMode, isFalse);
      },
    );

    test(
      'codex initial on-failure approval policy falls back to on-request',
      () {
        final cubit = ChatSessionCubit(
          sessionId: 's1',
          provider: Provider.codex,
          bridge: mockBridge,
          streamingCubit: streamingCubit,
          initialPermissionMode: PermissionMode.acceptEdits,
          initialCodexApprovalPolicy: CodexApprovalPolicy.onFailure,
        );
        addTearDown(cubit.close);

        expect(cubit.state.codexApprovalPolicy, CodexApprovalPolicy.onRequest);
      },
    );

    test('codex auto review mode sends on-request with auto reviewer', () {
      final cubit = ChatSessionCubit(
        sessionId: 's1',
        provider: Provider.codex,
        bridge: mockBridge,
        streamingCubit: streamingCubit,
        initialPermissionMode: PermissionMode.acceptEdits,
      );
      addTearDown(cubit.close);

      cubit.setCodexApprovalPolicy(
        CodexApprovalPolicy.onRequest,
        approvalsReviewer: 'auto_review',
      );

      expect(cubit.state.codexApprovalPolicy, CodexApprovalPolicy.onRequest);
      expect(cubit.state.codexApprovalsReviewer, 'auto_review');
      final payload = jsonDecode(
        mockBridge.sentMessages.last.toJson(),
      ) as Map<String, dynamic>;
      expect(payload['approvalPolicy'], 'on-request');
      expect(payload['approvalsReviewer'], 'auto_review');
    });

    test(
      'codex sandbox-only system message does not reset execution mode',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        await Future.microtask(() {});

        mockBridge.emitMessage(
          const SystemMessage(
            subtype: 'set_permission_mode',
            provider: 'codex',
            permissionMode: 'bypassPermissions',
            executionMode: 'fullAccess',
            planMode: false,
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        expect(cubit.state.executionMode, ExecutionMode.fullAccess);

        mockBridge.emitMessage(
          const SystemMessage(
            subtype: 'session_created',
            provider: 'codex',
            sandboxMode: 'off',
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        expect(cubit.state.executionMode, ExecutionMode.fullAccess);
        expect(cubit.state.planMode, isFalse);
      },
    );

    test('permission request sets approval state', () async {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});

      const permMsg = PermissionRequestMessage(
        toolUseId: 'tool-1',
        toolName: 'bash',
        input: {'command': 'ls'},
      );
      mockBridge.emitMessage(permMsg, sessionId: 's1');
      await Future.microtask(() {});

      expect(cubit.state.approval, isA<ApprovalPermission>());
      final perm = cubit.state.approval as ApprovalPermission;
      expect(perm.toolUseId, 'tool-1');
      expect(perm.request.toolName, 'bash');
    });

    test('sendMessage adds user entry and sends to bridge', () async {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});

      cubit.sendMessage('Hello Claude');

      expect(cubit.state.entries, hasLength(1));
      expect(cubit.state.entries.first, isA<UserChatEntry>());
      final entry = cubit.state.entries.first as UserChatEntry;
      expect(entry.text, 'Hello Claude');
      expect(entry.clientMessageId, isNotNull);

      expect(mockBridge.sentMessages, hasLength(1));
      final payload = jsonDecode(
        mockBridge.sentMessages.single.toJson(),
      ) as Map<String, dynamic>;
      expect(payload['clientMessageId'], entry.clientMessageId);
      expect(payload.containsKey('baseSeq'), isFalse);
    });

    test('sendMessage is rejected when the input cannot be queued', () async {
      mockBridge.inputQueueError = StateError('Queue storage failed');
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});

      final accepted = await cubit.sendMessage('Keep this draft');

      expect(accepted, isFalse);
      expect(cubit.state.entries, isEmpty);
      expect(mockBridge.sentMessages, isEmpty);
    });

    test('restores pending outbox input into the chat', () async {
      mockBridge.pendingInputMessages.add(
        ClientMessage.input(
          'queued while offline',
          sessionId: 's1',
          clientMessageId: 'cm-restored-outbox',
        ),
      );
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future<void>.delayed(Duration.zero);

      final entry = cubit.state.entries.single as UserChatEntry;
      expect(entry.text, 'queued while offline');
      expect(entry.clientMessageId, 'cm-restored-outbox');
      expect(entry.status, MessageStatus.queued);
    });

    test(
      'restores attempted input without marking it safe to resend',
      () async {
        mockBridge.pendingInputMessages.add(
          ClientMessage.input(
            'possibly delivered input',
            sessionId: 's1',
            clientMessageId: 'cm-attempted-outbox',
          ),
        );
        mockBridge.attemptedInputClientMessageIds.add('cm-attempted-outbox');
        final cubit = createCubit('s1');
        addTearDown(cubit.close);
        await Future<void>.delayed(Duration.zero);

        final entry = cubit.state.entries.single as UserChatEntry;
        expect(entry.text, 'possibly delivered input');
        expect(entry.status, MessageStatus.sending);
      },
    );

    test('waits for pending Codex input restoration before sending', () async {
      mockBridge.pendingInputRestoreGate = Completer<void>();
      mockBridge.pendingInputMessages.add(
        ClientMessage.input(
          'already queued',
          sessionId: 's1',
          clientMessageId: 'cm-restoring',
        ),
      );
      final cubit = createCubit('s1', provider: Provider.codex);
      addTearDown(cubit.close);

      final sendFuture = cubit.sendMessage('new input');
      await Future<void>.delayed(Duration.zero);
      expect(mockBridge.sentMessages, isEmpty);

      mockBridge.pendingInputRestoreGate!.complete();
      expect(await sendFuture, isFalse);
      expect(cubit.state.queuedInput?.text, 'already queued');
      expect(mockBridge.sentMessages, isEmpty);
    });

    test('Codex /goal command sets goal without creating a chat turn', () {
      final cubit = createCubit('s1', provider: Provider.codex);
      addTearDown(cubit.close);

      cubit.sendMessage('/goal Goal機能をSozoroに追加する');

      expect(cubit.state.entries, isEmpty);
      expect(mockBridge.sentMessages, hasLength(1));
      expect(
        jsonDecode(mockBridge.sentMessages.single.toJson()),
        <String, dynamic>{
          'type': 'set_goal',
          'sessionId': 's1',
          'objective': 'Goal機能をSozoroに追加する',
        },
      );
    });

    test('Codex /goal subcommands use goal RPCs instead of objectives', () {
      final cubit = createCubit('s1', provider: Provider.codex);
      addTearDown(cubit.close);

      cubit.sendMessage('/goal pause');
      cubit.sendMessage('/goal resume');
      cubit.sendMessage('/goal clear');

      expect(cubit.state.entries, isEmpty);
      expect(
        mockBridge.sentMessages
            .map((message) => jsonDecode(message.toJson()))
            .toList(),
        [
          {'type': 'set_goal', 'sessionId': 's1', 'status': 'paused'},
          {'type': 'set_goal', 'sessionId': 's1', 'status': 'active'},
          {'type': 'clear_goal', 'sessionId': 's1'},
        ],
      );
    });

    test(
      'recovery follows Bridge acknowledgement and reconnect snapshots',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        cubit.setCodexRecovery(true);
        expect(cubit.state.recovery, isNull);
        expect(jsonDecode(mockBridge.sentMessages.last.toJson()), {
          'type': 'set_codex_recovery',
          'sessionId': 's1',
          'enabled': true,
        });
        mockBridge.emitMessage(
          const CodexRecoveryStateMessage(
            sessionId: 's1',
            recovery: CodexRecoveryInfo(
              enabled: true,
              phase: 'waiting',
              attempts: 2,
            ),
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});
        expect(cubit.state.recovery?.phase, 'waiting');
        cubit.cancelCodexRecovery();
        expect(
          jsonDecode(mockBridge.sentMessages.last.toJson())['type'],
          'cancel_codex_recovery',
        );
        mockBridge.emitMessage(
          const CodexRecoveryStateMessage(
            sessionId: 's1',
            recovery: CodexRecoveryInfo(),
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});
        expect(cubit.state.recovery?.enabled, false);
      },
    );

    test('Codex requests persisted goal after app-server init', () async {
      final cubit = createCubit('s1', provider: Provider.codex);
      addTearDown(cubit.close);

      mockBridge.emitMessage(
        const SystemMessage(subtype: 'init', sessionId: 'thread-1'),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      expect(jsonDecode(mockBridge.sentMessages.single.toJson()), {
        'type': 'get_goal',
        'sessionId': 's1',
        'background': true,
      });
    });

    test(
      'Codex goal state supports refresh, pause, resume, and clear',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);

        cubit.sendMessage('/goal');
        expect(jsonDecode(mockBridge.sentMessages.single.toJson()), {
          'type': 'get_goal',
          'sessionId': 's1',
        });

        const goal = CodexGoal(
          threadId: 'thread-1',
          objective: 'Persisted goal',
          status: CodexThreadGoalStatus.active,
          tokenBudget: null,
          tokensUsed: 10,
          timeUsedSeconds: 5,
          createdAt: 1,
          updatedAt: 2,
        );
        mockBridge.emitMessage(
          const GoalStateMessage(sessionId: 's1', goal: goal),
          sessionId: 's1',
        );
        await Future.microtask(() {});
        expect(cubit.state.goal, goal);

        mockBridge.sentMessages.clear();
        cubit.toggleGoalPaused();
        expect(jsonDecode(mockBridge.sentMessages.single.toJson()), {
          'type': 'set_goal',
          'sessionId': 's1',
          'status': 'paused',
        });

        mockBridge.emitMessage(
          const GoalStateMessage(
            sessionId: 's1',
            goal: CodexGoal(
              threadId: 'thread-1',
              objective: 'Persisted goal',
              status: CodexThreadGoalStatus.paused,
              tokenBudget: null,
              tokensUsed: 10,
              timeUsedSeconds: 5,
              createdAt: 1,
              updatedAt: 3,
            ),
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});
        mockBridge.sentMessages.clear();
        cubit.toggleGoalPaused();
        expect(jsonDecode(mockBridge.sentMessages.single.toJson()), {
          'type': 'set_goal',
          'sessionId': 's1',
          'status': 'active',
        });

        mockBridge.sentMessages.clear();
        cubit.clearGoal();
        expect(jsonDecode(mockBridge.sentMessages.single.toJson()), {
          'type': 'clear_goal',
          'sessionId': 's1',
        });
      },
    );

    test('sendMessage while disconnected queues entry with baseSeq', () async {
      mockBridge.connected = false;
      mockBridge.historySeqBySession['s1'] = 9;
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});

      cubit.sendMessage('Offline input');

      final entry = cubit.state.entries.single as UserChatEntry;
      expect(entry.status, MessageStatus.queued);
      expect(entry.clientMessageId, isNotNull);

      final payload = jsonDecode(
        mockBridge.sentMessages.single.toJson(),
      ) as Map<String, dynamic>;
      expect(payload['clientMessageId'], entry.clientMessageId);
      expect(payload['baseSeq'], 9);
    });

    test(
      'codex sendMessage while disconnected uses queued input panel state',
      () async {
        mockBridge.connected = false;
        mockBridge.historySeqBySession['s1'] = 7;
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        await Future.microtask(() {});

        await cubit.sendMessage('Offline Codex input');
        await cubit.sendMessage('Second input is blocked');

        expect(cubit.state.entries.whereType<UserChatEntry>(), isEmpty);
        expect(cubit.state.queuedInput?.text, 'Offline Codex input');
        expect(
          ChatSessionCubit.isOfflineQueuedInput(cubit.state.queuedInput),
          isTrue,
        );
        expect(mockBridge.sentMessages, hasLength(1));

        final payload = jsonDecode(
          mockBridge.sentMessages.single.toJson(),
        ) as Map<String, dynamic>;
        expect(payload['type'], 'input');
        expect(payload['text'], 'Offline Codex input');
        expect(payload['baseSeq'], 7);
        expect(
          ChatSessionCubit.offlineQueuedClientMessageId(
            cubit.state.queuedInput,
          ),
          payload['clientMessageId'],
        );

        mockBridge.emitMessage(
          InputAckMessage(
            sessionId: 's1',
            clientMessageId: payload['clientMessageId'] as String,
            acceptedSeq: 8,
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});
        expect(cubit.state.queuedInput, isNull);
      },
    );

    test(
      'codex online input moves to queue panel when delivery ack is slow',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        mockBridge.emitMessage(
          const StatusMessage(status: ProcessStatus.idle),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        await cubit.sendMessage('Slow online Codex input');

        var users = cubit.state.entries.whereType<UserChatEntry>().toList();
        expect(users, hasLength(1));
        expect(users.single.status, MessageStatus.sending);
        expect(cubit.state.queuedInput, isNull);

        await Future<void>.delayed(const Duration(milliseconds: 650));

        users = cubit.state.entries.whereType<UserChatEntry>().toList();
        expect(users, isEmpty);
        expect(cubit.state.queuedInput?.text, 'Slow online Codex input');
        expect(
          ChatSessionCubit.isDeliveryPendingQueuedInput(
            cubit.state.queuedInput,
          ),
          isTrue,
        );

        final payload = jsonDecode(
          mockBridge.sentMessages.single.toJson(),
        ) as Map<String, dynamic>;
        mockBridge.emitMessage(
          InputAckMessage(
            sessionId: 's1',
            clientMessageId: payload['clientMessageId'] as String,
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        expect(cubit.state.queuedInput, isNull);
        users = cubit.state.entries.whereType<UserChatEntry>().toList();
        expect(users, hasLength(1));
        expect(users.single.text, 'Slow online Codex input');
        expect(users.single.status, MessageStatus.sent);
      },
    );

    test(
      'codex online input ack before delay keeps normal message entry',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        mockBridge.emitMessage(
          const StatusMessage(status: ProcessStatus.idle),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        await cubit.sendMessage('Fast online Codex input');
        final payload = jsonDecode(
          mockBridge.sentMessages.single.toJson(),
        ) as Map<String, dynamic>;
        mockBridge.emitMessage(
          InputAckMessage(
            sessionId: 's1',
            clientMessageId: payload['clientMessageId'] as String,
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});
        await Future<void>.delayed(const Duration(milliseconds: 650));

        final users = cubit.state.entries.whereType<UserChatEntry>().toList();
        expect(users, hasLength(1));
        expect(users.single.status, MessageStatus.sent);
        expect(cubit.state.queuedInput, isNull);
      },
    );

    group('Claude input delivery', () {
      Future<ChatSessionCubit> runningClaude() async {
        mockBridge.inputDelivery = true;
        final cubit = createCubit('s1', provider: Provider.claude);
        addTearDown(cubit.close);
        mockBridge.emitMessage(
          const StatusMessage(status: ProcessStatus.running),
          sessionId: 's1',
        );
        await Future.microtask(() {});
        return cubit;
      }

      test('sends the chosen delivery and holds the panel slot', () async {
        final cubit = await runningClaude();

        await cubit.sendMessage(
          'after this turn',
          delivery: InputDelivery.queue,
        );

        final payload = jsonDecode(
          mockBridge.sentMessages.single.toJson(),
        ) as Map<String, dynamic>;
        expect(payload['delivery'], 'queue');
        expect(cubit.state.entries.whereType<UserChatEntry>(), isEmpty);

        mockBridge.emitMessage(
          InputAckMessage(
            sessionId: 's1',
            clientMessageId: payload['clientMessageId'] as String,
            queued: true,
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});
        mockBridge.emitMessage(
          const ConversationQueueMessage(
            sessionId: 's1',
            limit: 1,
            items: [
              QueuedInputItem(
                itemId: 'q1',
                text: 'after this turn',
                createdAt: '2026-10-31T00:00:00.000Z',
              ),
            ],
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        expect(cubit.state.queuedInput?.itemId, 'q1');
        cubit.steerQueuedInput(cubit.state.queuedInput!);
        expect(jsonDecode(mockBridge.sentMessages.last.toJson()), {
          'type': 'steer_queued_input',
          'sessionId': 's1',
          'itemId': 'q1',
        });
      });

      test('steered input becomes a sent entry on ack', () async {
        final cubit = await runningClaude();

        await cubit.sendMessage(
          'also check tests',
          delivery: InputDelivery.steer,
        );
        final payload = jsonDecode(
          mockBridge.sentMessages.single.toJson(),
        ) as Map<String, dynamic>;
        expect(payload['delivery'], 'steer');

        mockBridge.emitMessage(
          InputAckMessage(
            sessionId: 's1',
            clientMessageId: payload['clientMessageId'] as String,
            queued: false,
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        final users = cubit.state.entries.whereType<UserChatEntry>().toList();
        expect(users, hasLength(1));
        expect(users.single.text, 'also check tests');
        expect(users.single.status, MessageStatus.sent);
        expect(cubit.state.queuedInput, isNull);
      });

      test(
        'older Bridges keep the immediate Claude transcript entry',
        () async {
          mockBridge.inputDelivery = false;
          final cubit = createCubit('s1', provider: Provider.claude);
          addTearDown(cubit.close);
          mockBridge.emitMessage(
            const StatusMessage(status: ProcessStatus.running),
            sessionId: 's1',
          );
          await Future.microtask(() {});

          await cubit.sendMessage('legacy follow-up');

          expect(
            cubit.state.entries.whereType<UserChatEntry>().single.text,
            'legacy follow-up',
          );
          expect(
            (jsonDecode(
              mockBridge.sentMessages.single.toJson(),
            ) as Map<String, dynamic>).containsKey('delivery'),
            isFalse,
          );
        },
      );
    });

    test('codex first input sent while starting is shown when ack arrives before delay', () async {
      final cubit = createCubit('s1', provider: Provider.codex);
      addTearDown(cubit.close);
      await Future.microtask(() {});

      expect(cubit.state.status, ProcessStatus.starting);

      await cubit.sendMessage('First Codex input while starting');

      expect(cubit.state.entries.whereType<UserChatEntry>(), isEmpty);
      expect(cubit.state.queuedInput, isNull);

      final payload = jsonDecode(
        mockBridge.sentMessages.single.toJson(),
      ) as Map<String, dynamic>;
      mockBridge.emitMessage(
        InputAckMessage(
          sessionId: 's1',
          clientMessageId: payload['clientMessageId'] as String,
          queued: false,
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});
      await Future<void>.delayed(const Duration(milliseconds: 650));

      final users = cubit.state.entries.whereType<UserChatEntry>().toList();
      expect(users, hasLength(1));
      expect(users.single.text, 'First Codex input while starting');
      expect(users.single.status, MessageStatus.sent);
      expect(cubit.state.queuedInput, isNull);
    });

    test(
      'answered question cards do not advance Codex user-turn IDs',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        mockBridge.emitMessage(
          const StatusMessage(status: ProcessStatus.idle),
          sessionId: 's1',
        );
        mockBridge.emitMessage(
          const PermissionRequestMessage(
            toolUseId: 'ask-1',
            toolName: 'AskUserQuestion',
            input: {
              'questions': [
                {
                  'id': 'sound',
                  'question': 'Which sound?',
                  'options': [
                    {'label': 'Birds'},
                  ],
                },
              ],
            },
          ),
          sessionId: 's1',
        );
        await Future<void>.delayed(Duration.zero);

        cubit.answer('ask-1', 'Birds');
        mockBridge.emitMessage(
          const StatusMessage(status: ProcessStatus.idle),
          sessionId: 's1',
        );
        await Future<void>.delayed(Duration.zero);
        expect(
          cubit.state.entries.whereType<QuestionAnswerChatEntry>(),
          hasLength(1),
        );

        await cubit.sendMessage('Follow-up prompt');

        final followUp = cubit.state.entries
            .whereType<UserChatEntry>()
            .singleWhere((entry) => entry.text == 'Follow-up prompt');
        expect(followUp.messageUuid, 'codex:user-turn:1');
      },
    );

    test('codex restored user input delta does not duplicate delivery pending entry', () async {
      final cubit = createCubit('s1', provider: Provider.codex);
      addTearDown(cubit.close);
      mockBridge.emitMessage(
        const StatusMessage(status: ProcessStatus.idle),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      await cubit.sendMessage('Restored pending input');
      final payload = jsonDecode(
        mockBridge.sentMessages.single.toJson(),
      ) as Map<String, dynamic>;
      final clientMessageId = payload['clientMessageId'] as String;

      await Future<void>.delayed(const Duration(milliseconds: 650));
      mockBridge.emitMessage(
        InputAckMessage(sessionId: 's1', clientMessageId: clientMessageId),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      expect(cubit.state.queuedInput, isNull);
      expect(cubit.state.entries.whereType<UserChatEntry>(), hasLength(1));

      mockBridge.emitMessage(
        UserInputMessage(
          text: 'Restored pending input',
          clientMessageId: clientMessageId,
          timestamp: '2026-04-28T12:00:00.000Z',
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      final users = cubit.state.entries.whereType<UserChatEntry>().toList();
      expect(users, hasLength(1));
      expect(users.single.text, 'Restored pending input');
      expect(users.single.status, MessageStatus.sent);
    });

    test(
      'codex user_input with UUID and no local entry is displayed',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);

        mockBridge.emitMessage(
          const UserInputMessage(
            text: 'Message from another client',
            userMessageUuid: 'codex:user-turn:7',
            timestamp: '2026-04-28T12:00:00.000Z',
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        final users = cubit.state.entries.whereType<UserChatEntry>().toList();
        expect(users, hasLength(1));
        expect(users.single.text, 'Message from another client');
        expect(users.single.status, MessageStatus.sent);
        expect(users.single.messageUuid, 'codex:user-turn:7');
      },
    );

    test(
      'duplicate codex UUID user_input does not add a second entry',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        const userInput = UserInputMessage(
          text: 'Steered queued message',
          userMessageUuid: 'codex:user-turn:8',
          timestamp: '2026-04-28T12:00:00.000Z',
        );

        mockBridge.emitMessage(userInput, sessionId: 's1');
        mockBridge.emitMessage(userInput, sessionId: 's1');
        await Future.microtask(() {});

        final users = cubit.state.entries.whereType<UserChatEntry>().toList();
        expect(users, hasLength(1));
        expect(users.single.text, 'Steered queued message');
        expect(users.single.messageUuid, 'codex:user-turn:8');
      },
    );

    test(
      'history replace keeps live tail without duplicating matched user input',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        mockBridge.emitMessage(
          const StatusMessage(status: ProcessStatus.idle),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        mockBridge.emitMessage(
          const SystemMessage(subtype: 'init', provider: 'codex'),
          sessionId: 's1',
        );
        await cubit.sendMessage('History matched input');
        final payload = mockBridge.sentMessages
            .map(
              (message) => jsonDecode(message.toJson()) as Map<String, dynamic>,
            )
            .singleWhere((message) => message['type'] == 'input');
        final clientMessageId = payload['clientMessageId'] as String;
        mockBridge.emitMessage(
          AssistantServerMessage(
            message: AssistantMessage(
              id: 'a1',
              role: 'assistant',
              content: [const TextContent(text: 'live tail')],
              model: 'codex',
            ),
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        mockBridge.emitMessage(
          HistoryMessage(
            messages: [
              UserInputMessage(
                text: 'History matched input',
                clientMessageId: clientMessageId,
                timestamp: '2026-04-28T12:00:00.000Z',
              ),
            ],
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        final users = cubit.state.entries.whereType<UserChatEntry>().toList();
        expect(users, hasLength(1));
        expect(users.single.text, 'History matched input');
        expect(
          cubit.state.entries.whereType<ServerChatEntry>().where(
            (entry) => entry.message is AssistantServerMessage,
          ),
          hasLength(1),
        );
      },
    );

    test(
      'history replace keeps completed live assistant missing from snapshot',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        const result = ResultMessage(subtype: 'success', sessionId: 'thread-1');
        final assistant = AssistantServerMessage(
          message: AssistantMessage(
            id: 'assistant-1',
            role: 'assistant',
            content: const [TextContent(text: 'Completed live response')],
            model: 'codex',
          ),
        );

        mockBridge.emitMessage(
          const StreamDeltaMessage(text: 'Completed live response'),
          sessionId: 's1',
        );
        mockBridge.emitMessage(assistant, sessionId: 's1');
        mockBridge.emitMessage(result, sessionId: 's1');
        await pumpEventQueue();

        mockBridge.emitMessage(
          const HistoryMessage(messages: [result]),
          sessionId: 's1',
        );
        await pumpEventQueue();

        final assistants = cubit.state.entries
            .whereType<ServerChatEntry>()
            .map((entry) => entry.message)
            .whereType<AssistantServerMessage>()
            .toList();
        expect(assistants, hasLength(1));
        expect(assistants.single.message.content, const [
          TextContent(text: 'Completed live response'),
        ]);
        expect(streamingCubit.state.isStreaming, isFalse);
      },
    );

    test(
      'history replace keeps richer live content for the same assistant id',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        final completeAssistant = AssistantServerMessage(
          message: AssistantMessage(
            id: 'assistant-1',
            role: 'assistant',
            content: const [TextContent(text: 'Complete response')],
            model: 'codex',
          ),
        );
        final incompleteAssistant = AssistantServerMessage(
          message: AssistantMessage(
            id: 'assistant-1',
            role: 'assistant',
            content: const [TextContent(text: '')],
            model: 'codex',
          ),
        );

        mockBridge.emitMessage(completeAssistant, sessionId: 's1');
        await pumpEventQueue();
        mockBridge.emitMessage(
          HistoryMessage(messages: [incompleteAssistant]),
          sessionId: 's1',
        );
        await pumpEventQueue();

        final assistant = cubit.state.entries
            .whereType<ServerChatEntry>()
            .map((entry) => entry.message)
            .whereType<AssistantServerMessage>()
            .single;
        expect(assistant.message.content, const [
          TextContent(text: 'Complete response'),
        ]);
      },
    );

    test(
      'history replace deduplicates matching assistants with different ids',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        final liveAssistant = AssistantServerMessage(
          message: AssistantMessage(
            id: 'live-assistant-id',
            role: 'assistant',
            content: const [TextContent(text: 'Completed response')],
            model: 'codex',
          ),
        );
        final historyAssistant = AssistantServerMessage(
          message: AssistantMessage(
            id: 'history-assistant-id',
            role: 'assistant',
            content: const [TextContent(text: 'Completed response')],
            model: 'codex',
          ),
        );

        mockBridge.emitMessage(liveAssistant, sessionId: 's1');
        await pumpEventQueue();
        mockBridge.emitMessage(
          HistoryMessage(messages: [historyAssistant]),
          sessionId: 's1',
        );
        await pumpEventQueue();

        final assistants = cubit.state.entries
            .whereType<ServerChatEntry>()
            .map((entry) => entry.message)
            .whereType<AssistantServerMessage>()
            .toList();
        expect(assistants, hasLength(1));
        expect(assistants.single.message.id, 'history-assistant-id');
      },
    );

    test('stale history keeps live summary tool results hidden', () async {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);

      mockBridge.emitMessage(
        const HistoryMessage(
          messages: [
            UserInputMessage(
              text: 'Previous turn',
              userMessageUuid: 'previous-turn',
            ),
          ],
        ),
        sessionId: 's1',
      );
      await pumpEventQueue();

      mockBridge.emitMessage(
        const UserInputMessage(
          text: 'Current turn',
          userMessageUuid: 'current-turn',
        ),
        sessionId: 's1',
      );
      mockBridge.emitMessage(
        const ToolResultMessage(toolUseId: 'live-tool', content: 'live result'),
        sessionId: 's1',
      );
      mockBridge.emitMessage(
        const ToolUseSummaryMessage(
          summary: 'Live summary',
          precedingToolUseIds: ['live-tool'],
        ),
        sessionId: 's1',
      );
      await pumpEventQueue();
      expect(cubit.state.hiddenToolUseIds, {'live-tool'});

      mockBridge.emitMessage(
        const HistoryMessage(
          messages: [
            UserInputMessage(
              text: 'Previous turn',
              userMessageUuid: 'previous-turn',
            ),
          ],
        ),
        sessionId: 's1',
      );
      await pumpEventQueue();

      final messages = cubit.state.entries.whereType<ServerChatEntry>().map(
        (entry) => entry.message,
      );
      expect(messages.whereType<ToolUseSummaryMessage>(), hasLength(1));
      expect(cubit.state.hiddenToolUseIds, {'live-tool'});
    });

    test(
      'history delta deduplicates current-turn messages with different ids',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        final liveAssistant = AssistantServerMessage(
          message: AssistantMessage(
            id: 'live-assistant-id',
            role: 'assistant',
            content: const [TextContent(text: 'Completed response')],
            model: 'codex',
          ),
        );
        final historyAssistant = AssistantServerMessage(
          messageUuid: 'history-item-id',
          message: AssistantMessage(
            id: 'history-assistant-id',
            role: 'assistant',
            content: const [TextContent(text: 'Completed response')],
            model: 'codex',
          ),
        );
        const liveResult = ResultMessage(
          subtype: 'success',
          result: 'Completed response',
          sessionId: 'live-thread-id',
        );
        const historyResult = ResultMessage(
          subtype: 'success',
          result: 'Completed response',
          sessionId: 'canonical-thread-id',
        );

        mockBridge.emitMessage(liveAssistant, sessionId: 's1');
        mockBridge.emitMessage(liveResult, sessionId: 's1');
        await pumpEventQueue();
        mockBridge.emitMessage(historyAssistant, sessionId: 's1');
        mockBridge.emitMessage(historyResult, sessionId: 's1');
        await pumpEventQueue();

        final serverMessages = cubit.state.entries
            .whereType<ServerChatEntry>()
            .map((entry) => entry.message)
            .toList();
        expect(
          serverMessages.whereType<AssistantServerMessage>(),
          hasLength(1),
        );
        expect(serverMessages.whereType<ResultMessage>(), hasLength(1));
      },
    );

    test('deduplicates repeated guardian approvals in the same turn', () async {
      final cubit = createCubit('s1', provider: Provider.codex);
      addTearDown(cubit.close);
      const approval = GuardianApprovalMessage(
        risk: GuardianApprovalRisk.medium,
        reason: 'Launching the app writes files outside the workspace.',
        authorization: 'medium',
      );

      mockBridge.emitMessage(approval, sessionId: 's1');
      mockBridge.emitMessage(approval, sessionId: 's1');
      await pumpEventQueue();

      final approvals = cubit.state.entries
          .whereType<ServerChatEntry>()
          .map((entry) => entry.message)
          .whereType<GuardianApprovalMessage>();
      expect(approvals, hasLength(1));
    });

    test(
      'same-turn live assistants with matching text remain distinct',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        AssistantServerMessage assistant(String id) => AssistantServerMessage(
          message: AssistantMessage(
            id: id,
            role: 'assistant',
            content: const [TextContent(text: 'Same response')],
            model: 'codex',
          ),
        );

        mockBridge.emitMessage(assistant('assistant-1'), sessionId: 's1');
        mockBridge.emitMessage(assistant('assistant-2'), sessionId: 's1');
        await pumpEventQueue();

        final assistants = cubit.state.entries
            .whereType<ServerChatEntry>()
            .map((entry) => entry.message)
            .whereType<AssistantServerMessage>();
        expect(assistants, hasLength(2));
      },
    );

    test(
      'stale history keeps same-text assistant from the current turn',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        AssistantServerMessage assistant(String id) => AssistantServerMessage(
          message: AssistantMessage(
            id: id,
            role: 'assistant',
            content: const [TextContent(text: 'OK')],
            model: 'codex',
          ),
        );
        const firstUser = UserInputMessage(
          text: 'Same prompt',
          userMessageUuid: 'user-turn-1',
        );
        const secondUser = UserInputMessage(
          text: 'Same prompt',
          userMessageUuid: 'user-turn-2',
        );
        final initialHistory = HistoryMessage(
          messages: [firstUser, assistant('assistant-1'), secondUser],
        );
        final staleHistory = HistoryMessage(
          messages: [firstUser, assistant('assistant-1')],
        );

        mockBridge.emitMessage(initialHistory, sessionId: 's1');
        await pumpEventQueue();
        mockBridge.emitMessage(assistant('assistant-2'), sessionId: 's1');
        await pumpEventQueue();
        mockBridge.emitMessage(staleHistory, sessionId: 's1');
        await pumpEventQueue();

        final assistants = cubit.state.entries
            .whereType<ServerChatEntry>()
            .map((entry) => entry.message)
            .whereType<AssistantServerMessage>()
            .toList();
        expect(assistants, hasLength(2));
        expect(assistants.map((message) => message.message.id), [
          'assistant-1',
          'assistant-2',
        ]);
      },
    );

    test(
      'history replacement keeps omitted live tools before the turn result',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        const user = UserInputMessage(
          text: 'Inspect the project',
          userMessageUuid: 'user-turn-1',
        );
        final toolUse = AssistantServerMessage(
          message: AssistantMessage(
            id: 'tool-message-1',
            role: 'assistant',
            content: const [
              ToolUseContent(
                id: 'tool-1',
                name: 'Bash',
                input: {'command': 'git status'},
              ),
            ],
            model: 'codex',
          ),
        );
        const toolResult = ToolResultMessage(
          toolUseId: 'tool-1',
          toolName: 'Bash',
          content: 'On branch main',
        );
        final finalAnswer = AssistantServerMessage(
          message: AssistantMessage(
            id: 'assistant-final',
            role: 'assistant',
            content: const [TextContent(text: 'Everything is clean.')],
            model: 'codex',
          ),
        );
        const result = ResultMessage(subtype: 'success');

        for (final message in <ServerMessage>[
          user,
          toolUse,
          toolResult,
          finalAnswer,
          result,
        ]) {
          mockBridge.emitMessage(message, sessionId: 's1');
        }
        await pumpEventQueue();

        mockBridge.emitMessage(
          HistoryMessage(messages: [user, finalAnswer, result]),
          sessionId: 's1',
        );
        await pumpEventQueue();

        expect(
          cubit.state.entries.map((entry) {
            return switch (entry) {
              UserChatEntry() => 'user',
              ServerChatEntry(message: AssistantServerMessage(:final message))
                  when message.id == 'tool-message-1' =>
                'tool_use',
              ServerChatEntry(message: ToolResultMessage()) => 'tool_result',
              ServerChatEntry(message: AssistantServerMessage()) => 'assistant',
              ServerChatEntry(message: ResultMessage()) => 'result',
              _ => entry.runtimeType.toString(),
            };
          }),
          ['user', 'tool_use', 'tool_result', 'assistant', 'result'],
        );
      },
    );

    test('history replacement prefers canonical order without duplicating live entries', () async {
      final cubit = createCubit('s1', provider: Provider.codex);
      addTearDown(cubit.close);
      const user = UserInputMessage(
        text: 'Inspect the project',
        userMessageUuid: 'user-turn-1',
      );
      final assistant = AssistantServerMessage(
        message: AssistantMessage(
          id: 'assistant-final',
          role: 'assistant',
          content: const [TextContent(text: 'Everything is clean.')],
          model: 'codex',
        ),
      );
      const result = ResultMessage(subtype: 'success');

      for (final message in <ServerMessage>[user, result, assistant]) {
        mockBridge.emitMessage(message, sessionId: 's1');
      }
      await pumpEventQueue();

      mockBridge.emitMessage(
        HistoryMessage(messages: [user, assistant, result]),
        sessionId: 's1',
      );
      await pumpEventQueue();

      expect(
        cubit.state.entries.map((entry) {
          return switch (entry) {
            UserChatEntry() => 'user',
            ServerChatEntry(message: AssistantServerMessage()) => 'assistant',
            ServerChatEntry(message: ResultMessage()) => 'result',
            _ => entry.runtimeType.toString(),
          };
        }),
        ['user', 'assistant', 'result'],
      );
    });

    test(
      'history UUID matches a local client-id user at the turn boundary',
      () async {
        final cubit = createCubit('s1', provider: Provider.claude);
        addTearDown(cubit.close);

        cubit.sendMessage('Same prompt');
        await pumpEventQueue();
        expect(cubit.state.entries.whereType<UserChatEntry>(), hasLength(1));

        mockBridge.emitMessage(
          const HistoryMessage(
            messages: [
              UserInputMessage(
                text: 'Same prompt',
                userMessageUuid: 'server-user-uuid',
              ),
            ],
          ),
          sessionId: 's1',
        );
        await pumpEventQueue();

        final users = cubit.state.entries.whereType<UserChatEntry>().toList();
        expect(users, hasLength(1));
        expect(users.single.text, 'Same prompt');
      },
    );

    test(
      'identical assistant text in a later turn is not deduplicated',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        AssistantServerMessage assistant(String id) => AssistantServerMessage(
          message: AssistantMessage(
            id: id,
            role: 'assistant',
            content: const [TextContent(text: 'Same response')],
            model: 'codex',
          ),
        );

        mockBridge.emitMessage(assistant('assistant-1'), sessionId: 's1');
        mockBridge.emitMessage(
          const ResultMessage(subtype: 'success'),
          sessionId: 's1',
        );
        await pumpEventQueue();
        mockBridge.emitMessage(
          HistoryMessage(
            messages: [
              assistant('assistant-1'),
              const ResultMessage(subtype: 'success'),
            ],
          ),
          sessionId: 's1',
        );
        await pumpEventQueue();
        mockBridge.emitMessage(
          const UserInputMessage(
            text: 'Ask again',
            userMessageUuid: 'user-turn-2',
          ),
          sessionId: 's1',
        );
        await pumpEventQueue();
        expect(cubit.state.entries.whereType<UserChatEntry>(), hasLength(1));
        mockBridge.emitMessage(assistant('assistant-2'), sessionId: 's1');
        await pumpEventQueue();

        final assistants = cubit.state.entries
            .whereType<ServerChatEntry>()
            .map((entry) => entry.message)
            .whereType<AssistantServerMessage>();
        expect(assistants, hasLength(2));
      },
    );

    test(
      'codex assistant response clears delivery pending without ack',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        mockBridge.emitMessage(
          const StatusMessage(status: ProcessStatus.idle),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        cubit.sendMessage('Ack-less online Codex input');

        await Future<void>.delayed(const Duration(milliseconds: 650));
        expect(
          ChatSessionCubit.isDeliveryPendingQueuedInput(
            cubit.state.queuedInput,
          ),
          isTrue,
        );

        mockBridge.emitMessage(
          AssistantServerMessage(
            message: AssistantMessage(
              id: 'a1',
              role: 'assistant',
              content: [const TextContent(text: 'delivered')],
              model: 'codex',
            ),
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        expect(cubit.state.queuedInput, isNull);
        final users = cubit.state.entries.whereType<UserChatEntry>().toList();
        expect(users, hasLength(1));
        expect(users.single.text, 'Ack-less online Codex input');
        expect(users.single.status, MessageStatus.sent);
      },
    );

    test('codex delivery pending input can be locally dismissed', () async {
      final cubit = createCubit('s1', provider: Provider.codex);
      addTearDown(cubit.close);
      mockBridge.emitMessage(
        const StatusMessage(status: ProcessStatus.idle),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      cubit.sendMessage('Dismiss delivery pending');
      await Future<void>.delayed(const Duration(milliseconds: 650));

      final item = cubit.state.queuedInput!;
      expect(ChatSessionCubit.isDeliveryPendingQueuedInput(item), isTrue);

      cubit.cancelQueuedInput(item);

      expect(cubit.state.queuedInput, isNull);
      expect(mockBridge.sentMessages, hasLength(1));
    });

    test(
      'codex delivery pending input survives session cubit recreation',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        mockBridge.emitMessage(
          const StatusMessage(status: ProcessStatus.idle),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        await cubit.sendMessage('Recreate delivery pending');
        await cubit.close();

        await Future<void>.delayed(const Duration(milliseconds: 650));

        final restored = createCubit('s1', provider: Provider.codex);
        addTearDown(restored.close);
        await Future.microtask(() {});

        expect(restored.state.queuedInput?.text, 'Recreate delivery pending');
        expect(
          ChatSessionCubit.isDeliveryPendingQueuedInput(
            restored.state.queuedInput,
          ),
          isTrue,
        );

        final payload = jsonDecode(
          mockBridge.sentMessages.single.toJson(),
        ) as Map<String, dynamic>;
        mockBridge.emitMessage(
          InputAckMessage(
            sessionId: 's1',
            clientMessageId: payload['clientMessageId'] as String,
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        expect(restored.state.queuedInput, isNull);
        final users = restored.state.entries
            .whereType<UserChatEntry>()
            .toList();
        expect(users, hasLength(1));
        expect(users.single.text, 'Recreate delivery pending');
        expect(users.single.status, MessageStatus.sent);
      },
    );

    test(
      'codex hidden delivery pending input survives fast recreation and ack',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        mockBridge.emitMessage(
          const StatusMessage(status: ProcessStatus.idle),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        await cubit.sendMessage('Recreate before delivery delay');
        final payload = jsonDecode(
          mockBridge.sentMessages.single.toJson(),
        ) as Map<String, dynamic>;
        await cubit.close();

        final restored = createCubit('s1', provider: Provider.codex);
        addTearDown(restored.close);
        await Future.microtask(() {});

        expect(restored.state.queuedInput, isNull);

        mockBridge.emitMessage(
          InputAckMessage(
            sessionId: 's1',
            clientMessageId: payload['clientMessageId'] as String,
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});
        await Future<void>.delayed(const Duration(milliseconds: 650));

        expect(restored.state.queuedInput, isNull);
        final users = restored.state.entries
            .whereType<UserChatEntry>()
            .toList();
        expect(users, hasLength(1));
        expect(users.single.text, 'Recreate before delivery delay');
        expect(users.single.status, MessageStatus.sent);
      },
    );

    test(
      'canceling delivery pending input clears restored pending state',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        mockBridge.emitMessage(
          const StatusMessage(status: ProcessStatus.idle),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        cubit.sendMessage('Cancel restored delivery pending');
        await Future<void>.delayed(const Duration(milliseconds: 650));

        cubit.cancelQueuedInput(cubit.state.queuedInput!);
        await cubit.close();

        final restored = createCubit('s1', provider: Provider.codex);
        addTearDown(restored.close);
        await Future.microtask(() {});

        expect(restored.state.queuedInput, isNull);
      },
    );

    test(
      'codex sendMessage includes structured skills and app mentions',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        await Future.microtask(() {});

        mockBridge.emitMessage(
          const SystemMessage(
            subtype: 'supported_commands',
            provider: 'codex',
            skills: ['skill-creator'],
            skillMetadata: [
              CodexSkillMetadata(
                name: 'skill-creator',
                path: '/tmp/skill-creator/SKILL.md',
                description: 'Create a skill',
              ),
            ],
            apps: ['demo-app'],
            appMetadata: [
              CodexAppMetadata(
                id: 'demo-app',
                name: 'Demo App',
                description: 'Example connector',
              ),
            ],
            plugins: ['sample'],
            pluginMetadata: [
              CodexPluginMetadata(
                id: 'sample@test',
                name: 'sample',
                path: 'plugin://sample@test',
                marketplaceName: 'test',
                displayName: 'Sample Plugin',
                shortDescription: 'Example plugin',
              ),
            ],
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        await cubit.sendMessage(
          r'$skill-creator draft a skill and ask $demo-app with @sample',
        );

        expect(mockBridge.sentMessages, hasLength(1));
        final json = jsonDecode(
          mockBridge.sentMessages.single.toJson(),
        ) as Map<String, dynamic>;
        expect(json['skills'], [
          {'name': 'skill-creator', 'path': '/tmp/skill-creator/SKILL.md'},
        ]);
        expect(json['mentions'], [
          {'name': 'Demo App', 'path': 'app://demo-app'},
          {'name': 'Sample Plugin', 'path': 'plugin://sample@test'},
        ]);
      },
    );

    test('codex sendMessage converts slash skills to dollar skills', () async {
      final cubit = createCubit('s1', provider: Provider.codex);
      addTearDown(cubit.close);
      mockBridge.emitMessage(
        const StatusMessage(status: ProcessStatus.idle),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      mockBridge.emitMessage(
        const SystemMessage(
          subtype: 'supported_commands',
          provider: 'codex',
          skills: ['skill-creator'],
          skillMetadata: [
            CodexSkillMetadata(
              name: 'skill-creator',
              path: '/tmp/skill-creator/SKILL.md',
              description: 'Create a skill',
            ),
          ],
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      await cubit.sendMessage('/skill-creator draft one under /tmp');

      final json = jsonDecode(
        mockBridge.sentMessages.single.toJson(),
      ) as Map<String, dynamic>;
      expect(json['text'], r'$skill-creator draft one under /tmp');
      expect(json['skills'], [
        {'name': 'skill-creator', 'path': '/tmp/skill-creator/SKILL.md'},
      ]);
      final user = cubit.state.entries.whereType<UserChatEntry>().single;
      expect(user.text, r'$skill-creator draft one under /tmp');

      // A retry re-attaches the structured skill.
      mockBridge.sentMessages.clear();
      await cubit.retryMessage(user);
      final retried = jsonDecode(
        mockBridge.sentMessages.single.toJson(),
      ) as Map<String, dynamic>;
      expect(retried['skills'], [
        {'name': 'skill-creator', 'path': '/tmp/skill-creator/SKILL.md'},
      ]);
    });

    test('claude sendMessage converts dollar skills to slash skills', () async {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});

      mockBridge.emitMessage(
        const SystemMessage(
          subtype: 'supported_commands',
          slashCommands: ['review-pr', 'compact'],
          skills: ['review-pr', 'compact'],
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      await cubit.sendMessage(r'$review-pr 42 costs $5 $compact');

      final json = jsonDecode(
        mockBridge.sentMessages.single.toJson(),
      ) as Map<String, dynamic>;
      expect(json['text'], r'/review-pr 42 costs $5 $compact');
      expect(json.containsKey('skills'), isFalse);
    });

    test(
      'codex sendMessage includes structured file and directory mentions',
      () async {
        final cubit = createCubit(
          's1',
          provider: Provider.codex,
          initialProjectPath: '/tmp/project',
        );
        addTearDown(cubit.close);
        await Future.microtask(() {});

        await cubit.sendMessage(
          'Review @apps/mobile/ and @apps/mobile/lib/main.dart',
          mentionablePaths: const [
            'apps/',
            'apps/mobile/',
            'apps/mobile/lib/',
            'apps/mobile/lib/main.dart',
          ],
        );

        expect(mockBridge.sentMessages, hasLength(1));
        final json = jsonDecode(
          mockBridge.sentMessages.single.toJson(),
        ) as Map<String, dynamic>;
        expect(json['mentions'], [
          {'name': 'apps/mobile/', 'path': '/tmp/project/apps/mobile/'},
          {
            'name': 'apps/mobile/lib/main.dart',
            'path': '/tmp/project/apps/mobile/lib/main.dart',
          },
        ]);
      },
    );

    test('approve clears approval state and sends message', () async {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});

      const permMsg = PermissionRequestMessage(
        toolUseId: 'tool-1',
        toolName: 'bash',
        input: {'command': 'ls'},
      );
      mockBridge.emitMessage(permMsg, sessionId: 's1');
      await Future.microtask(() {});

      cubit.approve('tool-1');

      expect(cubit.state.approval, isA<ApprovalNone>());
      expect(mockBridge.sentMessages, hasLength(1));
    });

    test(
      'tool suggestion install keeps approval visible while pending',
      () async {
        final cubit = createCubit('s1');
        addTearDown(cubit.close);
        await Future.microtask(() {});

        const permission = PermissionRequestMessage(
          toolUseId: 'approval-0',
          toolName: 'ToolSuggestion',
          input: {'toolName': 'GitHub', 'installState': 'idle'},
        );
        mockBridge.emitMessage(permission, sessionId: 's1');
        await Future.microtask(() {});

        cubit.installToolSuggestion('approval-0');

        expect(cubit.state.approval, isA<ApprovalPermission>());
        expect(mockBridge.sentMessages, hasLength(1));
        expect(jsonDecode(mockBridge.sentMessages.single.toJson()), {
          'type': 'install_tool_suggestion',
          'toolUseId': 'approval-0',
          'sessionId': 's1',
        });
      },
    );

    test('server resolution clears a completed tool suggestion', () async {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});

      mockBridge.emitMessage(
        const PermissionRequestMessage(
          toolUseId: 'approval-0',
          toolName: 'ToolSuggestion',
          input: {'toolName': 'GitHub', 'installState': 'installing'},
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});
      mockBridge.emitMessage(
        const PermissionResolvedMessage(toolUseId: 'approval-0'),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      expect(cubit.state.approval, isA<ApprovalNone>());
    });

    test('approved permission is not restored by stale history', () async {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});
      const permission = PermissionRequestMessage(
        toolUseId: 'tool-1',
        toolName: 'bash',
        input: {'command': 'ls'},
      );

      mockBridge.emitMessage(permission, sessionId: 's1');
      await Future.microtask(() {});
      cubit.approve('tool-1');
      mockBridge.emitMessage(
        const HistoryMessage(
          messages: [
            permission,
            StatusMessage(status: ProcessStatus.waitingApproval),
          ],
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      expect(cubit.state.approval, isA<ApprovalNone>());
    });

    test(
      'tool result does not allow stale approval history to replay',
      () async {
        final cubit = createCubit('s1');
        addTearDown(cubit.close);
        await Future.microtask(() {});
        const permission = PermissionRequestMessage(
          toolUseId: 'tool-1',
          toolName: 'bash',
          input: {'command': 'ls'},
        );

        mockBridge.emitMessage(permission, sessionId: 's1');
        await Future.microtask(() {});
        cubit.reject('tool-1');
        mockBridge.emitMessage(
          const ToolResultMessage(toolUseId: 'tool-1', content: 'rejected'),
          sessionId: 's1',
        );
        mockBridge.emitMessage(
          const HistoryMessage(
            messages: [
              permission,
              StatusMessage(status: ProcessStatus.waitingApproval),
            ],
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        expect(cubit.state.approval, isA<ApprovalNone>());
      },
    );

    test('answered question is not restored by stale history', () async {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});
      final ask = AssistantServerMessage(
        message: AssistantMessage(
          id: 'ask-message',
          role: 'assistant',
          content: [
            const ToolUseContent(
              id: 'ask-1',
              name: 'AskUserQuestion',
              input: {
                'questions': [
                  {'question': 'Which option?'},
                ],
              },
            ),
          ],
          model: 'claude',
        ),
      );

      mockBridge.emitMessage(ask, sessionId: 's1');
      await Future.microtask(() {});
      cubit.answer('ask-1', 'A');
      mockBridge.emitMessage(
        HistoryMessage(
          messages: [
            ask,
            const StatusMessage(status: ProcessStatus.waitingApproval),
          ],
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      expect(cubit.state.approval, isA<ApprovalNone>());
    });

    test(
      'stale answered permission does not hide a later pending one',
      () async {
        final cubit = createCubit('s1');
        addTearDown(cubit.close);
        await Future.microtask(() {});
        const answered = PermissionRequestMessage(
          toolUseId: 'tool-answered',
          toolName: 'bash',
          input: {'command': 'first'},
        );
        const pending = PermissionRequestMessage(
          toolUseId: 'tool-pending',
          toolName: 'bash',
          input: {'command': 'second'},
        );

        mockBridge.emitMessage(answered, sessionId: 's1');
        await Future.microtask(() {});
        cubit.approve('tool-answered');
        mockBridge.emitMessage(
          const HistoryMessage(
            messages: [
              answered,
              pending,
              StatusMessage(status: ProcessStatus.waitingApproval),
            ],
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        expect(cubit.state.approval, isA<ApprovalPermission>());
        expect(
          (cubit.state.approval as ApprovalPermission).toolUseId,
          'tool-pending',
        );
      },
    );

    test(
      'answered permission remains suppressed after cubit recreation',
      () async {
        final firstCubit = createCubit('s1');
        await Future.microtask(() {});
        const permission = PermissionRequestMessage(
          toolUseId: 'tool-answered',
          toolName: 'bash',
          input: {'command': 'ls'},
        );
        mockBridge.emitMessage(permission, sessionId: 's1');
        await Future.microtask(() {});
        firstCubit.approve('tool-answered');
        await firstCubit.close();

        final recreatedCubit = createCubit('s1');
        addTearDown(recreatedCubit.close);
        await Future.microtask(() {});
        mockBridge.emitMessage(
          const HistoryMessage(
            messages: [
              permission,
              StatusMessage(status: ProcessStatus.waitingApproval),
            ],
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        expect(recreatedCubit.state.approval, isA<ApprovalNone>());
      },
    );

    test('approving ExitPlanMode also clears plan mode state', () async {
      final cubit = createCubit('s1', provider: Provider.codex);
      addTearDown(cubit.close);
      await Future.microtask(() {});

      mockBridge.emitMessage(
        const SystemMessage(
          subtype: 'set_permission_mode',
          provider: 'codex',
          permissionMode: 'plan',
          executionMode: 'default',
          planMode: true,
        ),
        sessionId: 's1',
      );
      mockBridge.emitMessage(
        const PermissionRequestMessage(
          toolUseId: 'tool-plan',
          toolName: 'ExitPlanMode',
          input: {'plan': 'Test plan'},
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.planMode, isTrue);
      expect(cubit.state.approval, isA<ApprovalPermission>());
      cubit.approve('tool-plan');

      expect(cubit.state.planMode, isFalse);
      expect(cubit.state.inPlanMode, isFalse);
      expect(cubit.state.permissionMode, PermissionMode.acceptEdits);
    });

    test('approving ExitPlanMode clears inPlanMode immediately', () async {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});

      mockBridge.emitMessage(
        AssistantServerMessage(
          message: AssistantMessage(
            id: 'plan-msg',
            role: 'assistant',
            content: [
              const TextContent(text: 'Plan ready'),
              const ToolUseContent(
                id: 'tool-exit-1',
                name: 'EnterPlanMode',
                input: {},
              ),
            ],
            model: 'claude',
          ),
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});
      mockBridge.emitMessage(
        const PermissionRequestMessage(
          toolUseId: 'tool-exit-1',
          toolName: 'ExitPlanMode',
          input: {'plan': 'Implementation Plan'},
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      expect(cubit.state.inPlanMode, isTrue);
      expect(cubit.state.approval, isA<ApprovalPermission>());

      cubit.approve('tool-exit-1');

      expect(cubit.state.approval, isA<ApprovalNone>());
      expect(cubit.state.inPlanMode, isFalse);
    });

    test('reject clears approval and plan mode', () async {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});

      const permMsg = PermissionRequestMessage(
        toolUseId: 'tool-1',
        toolName: 'EnterPlanMode',
        input: {},
      );
      mockBridge.emitMessage(permMsg, sessionId: 's1');
      await Future.microtask(() {});

      cubit.reject('tool-1', message: 'No thanks');

      expect(cubit.state.approval, isA<ApprovalNone>());
      expect(cubit.state.inPlanMode, false);
    });

    test('setPermissionMode updates local mode state immediately', () async {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});

      cubit.setPermissionMode(PermissionMode.plan);
      expect(cubit.state.permissionMode, PermissionMode.plan);
      expect(cubit.state.inPlanMode, isTrue);

      cubit.setPermissionMode(PermissionMode.defaultMode);
      expect(cubit.state.permissionMode, PermissionMode.defaultMode);
      expect(cubit.state.inPlanMode, isFalse);
    });

    test(
      'setCodexModel waits for confirmed state and sends bridge message',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);

        cubit.setCodexModel(
          ' gpt-5.4-mini ',
          reasoningEffort: ReasoningEffort.low,
        );

        expect(cubit.state.codexModel, isNull);
        expect(cubit.state.codexModelReasoningEffort, isNull);
        expect(mockBridge.sentMessages, hasLength(1));
        expect(jsonDecode(mockBridge.sentMessages.single.toJson()), {
          'type': 'set_codex_model',
          'model': 'gpt-5.4-mini',
          'modelReasoningEffort': 'low',
          'sessionId': 's1',
        });
      },
    );

    test('setCodexModel is ignored for non-Codex sessions', () async {
      final cubit = createCubit('s1', provider: Provider.claude);
      addTearDown(cubit.close);

      cubit.setCodexModel('gpt-5.4-mini', reasoningEffort: ReasoningEffort.low);

      expect(cubit.state.codexModel, isNull);
      expect(cubit.state.codexModelReasoningEffort, isNull);
      expect(mockBridge.sentMessages, isEmpty);
    });

    test('setCodexSpeed waits for Bridge confirmation', () async {
      final cubit = createCubit('s1', provider: Provider.codex);
      addTearDown(cubit.close);

      await Future.microtask(() {});
      cubit.setCodexSpeed(CodexSpeed.fast);

      expect(cubit.state.codexSpeed, CodexSpeed.standard);
      expect(jsonDecode(mockBridge.sentMessages.single.toJson()), {
        'type': 'set_codex_speed',
        'serviceTier': 'fast',
        'sessionId': 's1',
      });
    });

    test(
      'a later explicit speed choice is sent while confirmation is pending',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        await Future.microtask(() {});
        cubit.setCodexSpeed(CodexSpeed.fast);
        cubit.setCodexSpeed(CodexSpeed.standard);
        expect(
          mockBridge.sentMessages.map(
            (message) => (jsonDecode(message.toJson()) as Map)['serviceTier'],
          ),
          ['fast', 'standard'],
        );
        expect(cubit.state.codexSpeed, CodexSpeed.standard);
      },
    );

    test('a rejected speed change keeps the last confirmed setting', () async {
      final cubit = createCubit('s1', provider: Provider.codex);
      addTearDown(cubit.close);
      await Future.microtask(() {});
      const ultrafast = CodexSpeed('ultrafast', 'Ultrafast');
      cubit.setCodexSpeed(ultrafast);
      expect(cubit.state.codexSpeed, CodexSpeed.standard);
      mockBridge.emitMessage(
        const ErrorMessage(
          message: 'Speed unavailable',
          errorCode: 'set_codex_speed_rejected',
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});
      expect(cubit.state.codexSpeed, CodexSpeed.standard);
      mockBridge.emitMessage(
        const SystemMessage(
          subtype: 'set_codex_speed',
          serviceTier: 'ultrafast',
          provider: 'codex',
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});
      expect(cubit.state.codexSpeed, ultrafast);
    });

    test('permission mode rolls back on mode-change error', () async {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});

      cubit.setPermissionMode(PermissionMode.bypassPermissions);
      expect(cubit.state.permissionMode, PermissionMode.bypassPermissions);

      mockBridge.emitMessage(
        const ErrorMessage(
          message: 'Failed to set permission mode: forced test failure',
          errorCode: 'set_permission_mode_rejected',
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      expect(cubit.state.permissionMode, PermissionMode.defaultMode);
      expect(cubit.state.inPlanMode, isFalse);
    });

    test(
      'auto mode unavailable rolls back to previous permission mode',
      () async {
        final cubit = createCubit('s1');
        addTearDown(cubit.close);
        await Future.microtask(() {});

        cubit.setPermissionMode(PermissionMode.auto);
        expect(cubit.state.permissionMode, PermissionMode.auto);

        mockBridge.emitMessage(
          const ErrorMessage(
            message: 'Auto mode is unavailable in this environment. Keeping the current permission mode.',
            errorCode: 'auto_mode_unavailable',
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        expect(cubit.state.permissionMode, PermissionMode.defaultMode);
        expect(cubit.state.inPlanMode, isFalse);
      },
    );

    test('sandbox mode rolls back on mode-change error', () async {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});

      cubit.setSandboxMode(SandboxMode.on);
      expect(cubit.state.sandboxMode, SandboxMode.on);

      mockBridge.emitMessage(
        const ErrorMessage(
          message: 'Failed to set sandbox mode: forced test failure',
          errorCode: 'set_sandbox_mode_rejected',
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      expect(cubit.state.sandboxMode, SandboxMode.off);
    });

    test('history message adds entries', () async {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});

      final historyMsg = HistoryMessage(
        messages: [
          const StatusMessage(status: ProcessStatus.idle),
          AssistantServerMessage(
            message: AssistantMessage(
              id: 'a1',
              role: 'assistant',
              content: [TextContent(text: 'Hello!')],
              model: 'claude',
            ),
          ),
        ],
      );
      mockBridge.emitMessage(historyMsg, sessionId: 's1');
      await Future.microtask(() {});

      expect(cubit.state.entries, hasLength(1));
      expect(cubit.state.status, ProcessStatus.idle);
    });

    test('restores cached runtime messages before requesting history', () {
      mockBridge.cachedMessagesBySession['s1'] = [
        const StatusMessage(status: ProcessStatus.running),
        AssistantServerMessage(
          message: AssistantMessage(
            id: 'cached-a1',
            role: 'assistant',
            content: [const TextContent(text: 'Cached response')],
            model: 'claude',
          ),
        ),
      ];

      final cubit = createCubit('s1');
      addTearDown(cubit.close);

      expect(mockBridge.requestSessionHistoryCallCount, 1);
      expect(cubit.state.status, ProcessStatus.running);
      expect(cubit.state.entries, hasLength(1));
      final entry = cubit.state.entries.single as ServerChatEntry;
      final msg = entry.message as AssistantServerMessage;
      expect(
        (msg.message.content.single as TextContent).text,
        'Cached response',
      );
    });

    test('restores cached queue state without visible ack entries', () {
      mockBridge.cachedMessagesBySession['s1'] = [
        const InputAckMessage(sessionId: 's1', queued: true),
        const ConversationQueueMessage(
          sessionId: 's1',
          limit: 1,
          items: [
            QueuedInputItem(
              itemId: 'queued-1',
              text: 'Queued while busy',
              createdAt: '2026-04-28T00:00:00.000Z',
            ),
          ],
        ),
      ];

      final cubit = createCubit('s1', provider: Provider.codex);
      addTearDown(cubit.close);

      expect(cubit.state.entries, isEmpty);
      expect(cubit.state.queuedInput?.itemId, 'queued-1');
      expect(cubit.state.queuedInput?.text, 'Queued while busy');
    });

    test('result message adds cost', () async {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});

      const resultMsg = ResultMessage(
        subtype: 'completed',
        cost: 0.05,
        duration: 2.5,
        sessionId: 'claude-session-1',
      );
      mockBridge.emitMessage(resultMsg, sessionId: 's1');
      await Future.microtask(() {});

      expect(cubit.state.totalCost, 0.05);
    });

    test('retryMessage changes status to sending and resends', () async {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});

      cubit.sendMessage('Test message');
      expect(cubit.state.entries, hasLength(1));

      cubit.sendMessage('Retry me');
      final entryToRetry = cubit.state.entries.last as UserChatEntry;

      mockBridge.sentMessages.clear();
      cubit.retryMessage(entryToRetry);

      final retriedEntry = cubit.state.entries.last as UserChatEntry;
      expect(retriedEntry.status, MessageStatus.sending);
      expect(retriedEntry.text, 'Retry me');
      expect(mockBridge.sentMessages, hasLength(1));
    });

    test('build calls requestSessionHistory for the session', () {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);

      expect(mockBridge.requestSessionHistoryCallCount, 1);
      expect(mockBridge.lastRequestedSessionId, 's1');
    });

    test(
      'statusRefreshTimer stops when status changes from starting',
      () async {
        final cubit = createCubit('s1');
        addTearDown(cubit.close);
        await Future.microtask(() {});

        expect(cubit.state.status, ProcessStatus.starting);

        mockBridge.emitMessage(
          const StatusMessage(status: ProcessStatus.running),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        expect(cubit.state.status, ProcessStatus.running);
      },
    );

    test(
      'session-not-found stops history refresh and marks session unavailable',
      () async {
        final cubit = createCubit('missing-session');
        addTearDown(cubit.close);
        await Future.microtask(() {});

        expect(mockBridge.requestSessionHistoryCallCount, 1);
        mockBridge.emitMessage(
          const ErrorMessage(
            message: 'Session missing-session not found',
            errorCode: 'session_not_found',
            sessionId: 'missing-session',
          ),
          sessionId: 'missing-session',
        );
        await Future<void>.delayed(const Duration(milliseconds: 3100));

        expect(cubit.state.sessionUnavailable, isTrue);
        expect(mockBridge.requestSessionHistoryCallCount, 1);
      },
    );

    test(
      'ignores session-not-found errors scoped to another session',
      () async {
        final cubit = createCubit('s1');
        addTearDown(cubit.close);
        await Future.microtask(() {});

        mockBridge.emitMessage(
          const ErrorMessage(
            message: 'Session s2 not found',
            errorCode: 'session_not_found',
            sessionId: 's2',
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        expect(cubit.state.sessionUnavailable, isFalse);
      },
    );

    test('ignores unscoped structured session-not-found errors', () async {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});

      mockBridge.emitMessage(
        const ErrorMessage(
          message: 'Session s1 not found',
          errorCode: 'session_not_found',
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      expect(cubit.state.sessionUnavailable, isFalse);
    });

    test('ignores duplicate past history messages in same session', () async {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});

      final pastHistory = PastHistoryMessage(
        claudeSessionId: 'old',
        messages: [
          PastMessage(
            role: 'user',
            content: [TextContent(text: 'Hi')],
          ),
        ],
      );

      mockBridge.emitMessage(pastHistory, sessionId: 's1');
      mockBridge.emitMessage(pastHistory, sessionId: 's1');
      await Future.microtask(() {});

      expect(cubit.state.entries, hasLength(1));
      expect(cubit.state.entries.first, isA<UserChatEntry>());
    });

    test('refresh replaces the previous past-history snapshot', () async {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});

      mockBridge.emitMessage(
        const PastHistoryMessage(
          claudeSessionId: 'old',
          messages: [
            PastMessage(
              role: 'user',
              content: [TextContent(text: 'old')],
            ),
          ],
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});
      cubit.sendMessage('live');

      cubit.refreshHistory();
      mockBridge.emitMessage(
        const PastHistoryMessage(
          claudeSessionId: 'old',
          messages: [
            PastMessage(
              role: 'user',
              content: [TextContent(text: 'new 1')],
            ),
            PastMessage(
              role: 'assistant',
              content: [TextContent(text: 'new 2')],
            ),
          ],
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      expect(cubit.state.entries, hasLength(3));
      final text = cubit.state.entries.map((entry) {
        return switch (entry) {
          UserChatEntry(:final text) => text,
          ServerChatEntry(message: AssistantServerMessage(:final message)) =>
            message.content.whereType<TextContent>().map((c) => c.text).join(),
          _ => '',
        };
      }).toList();
      expect(text, ['new 1', 'new 2', 'live']);
    });

    test('refresh can replace past history with an empty snapshot', () async {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});

      mockBridge.emitMessage(
        const PastHistoryMessage(
          claudeSessionId: 'old',
          messages: [
            PastMessage(
              role: 'user',
              content: [TextContent(text: 'old')],
            ),
          ],
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});
      cubit.sendMessage('live');

      cubit.refreshHistory();
      mockBridge.emitMessage(
        const PastHistoryMessage(claudeSessionId: 'old', messages: []),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      expect(cubit.state.entries, hasLength(1));
      expect(cubit.state.entries.single, isA<UserChatEntry>());
      expect((cubit.state.entries.single as UserChatEntry).text, 'live');
    });

    test('queued messages are promoted to sent one-by-one when assistant responses arrive', () async {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});

      cubit.sendMessage('Message A');
      cubit.sendMessage('Message B');

      mockBridge.emitMessage(
        const InputAckMessage(sessionId: 's1', queued: true),
        sessionId: 's1',
      );
      await Future.microtask(() {});
      mockBridge.emitMessage(
        const InputAckMessage(sessionId: 's1', queued: true),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      var users = cubit.state.entries.whereType<UserChatEntry>().toList();
      expect(users.map((e) => e.status).toList(), [
        MessageStatus.queued,
        MessageStatus.queued,
      ]);

      mockBridge.emitMessage(
        AssistantServerMessage(
          message: AssistantMessage(
            id: 'a1',
            role: 'assistant',
            content: [TextContent(text: 'reply for A')],
            model: 'claude',
          ),
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      users = cubit.state.entries.whereType<UserChatEntry>().toList();
      expect(users.map((e) => e.status).toList(), [
        MessageStatus.sent,
        MessageStatus.queued,
      ]);
    });

    test('input_ack(sent) advances sending messages one-by-one', () async {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});

      cubit.sendMessage('Message A');
      cubit.sendMessage('Message B');

      mockBridge.emitMessage(
        const InputAckMessage(sessionId: 's1', queued: false),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      var users = cubit.state.entries.whereType<UserChatEntry>().toList();
      expect(users.map((e) => e.status).toList(), [
        MessageStatus.sent,
        MessageStatus.sending,
      ]);

      mockBridge.emitMessage(
        const InputAckMessage(sessionId: 's1', queued: false),
        sessionId: 's1',
      );
      await Future.microtask(() {});

      users = cubit.state.entries.whereType<UserChatEntry>().toList();
      expect(users.map((e) => e.status).toList(), [
        MessageStatus.sent,
        MessageStatus.sent,
      ]);
    });

    test(
      'input_ack with clientMessageId updates the matching message',
      () async {
        final cubit = createCubit('s1');
        addTearDown(cubit.close);
        await Future.microtask(() {});

        cubit.sendMessage('Message A');
        cubit.sendMessage('Message B');
        final users = cubit.state.entries.whereType<UserChatEntry>().toList();
        final secondClientMessageId = users[1].clientMessageId;

        mockBridge.emitMessage(
          InputAckMessage(
            sessionId: 's1',
            clientMessageId: secondClientMessageId,
            queued: false,
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        final updated = cubit.state.entries.whereType<UserChatEntry>().toList();
        expect(updated.map((e) => e.status).toList(), [
          MessageStatus.sending,
          MessageStatus.sent,
        ]);
      },
    );

    test(
      'input_rejected with clientMessageId fails only the matching message',
      () async {
        final cubit = createCubit('s1');
        addTearDown(cubit.close);
        await Future.microtask(() {});

        cubit.sendMessage('Message A');
        cubit.sendMessage('Message B');
        final users = cubit.state.entries.whereType<UserChatEntry>().toList();
        final firstClientMessageId = users[0].clientMessageId;

        mockBridge.emitMessage(
          InputRejectedMessage(
            sessionId: 's1',
            clientMessageId: firstClientMessageId,
            reason: 'conflict',
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        final updated = cubit.state.entries.whereType<UserChatEntry>().toList();
        expect(updated.map((e) => e.status).toList(), [
          MessageStatus.failed,
          MessageStatus.sending,
        ]);
      },
    );

    test(
      'Codex busy input with a reused turn UUID appears before its reply',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        await Future.microtask(() {});

        mockBridge.emitMessage(
          const StatusMessage(status: ProcessStatus.idle),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        await cubit.sendMessage('Rejected prompt');
        final rejectedPayload = jsonDecode(
          mockBridge.sentMessages.last.toJson(),
        ) as Map<String, dynamic>;
        final rejectedClientMessageId =
            rejectedPayload['clientMessageId'] as String;
        expect(
          (cubit.state.entries.whereType<UserChatEntry>().single).messageUuid,
          'codex:user-turn:1',
        );
        mockBridge.emitMessage(
          InputRejectedMessage(
            sessionId: 's1',
            clientMessageId: rejectedClientMessageId,
            reason: 'conflict',
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});
        expect(
          cubit.state.entries.whereType<UserChatEntry>().single.status,
          MessageStatus.failed,
        );

        mockBridge.emitMessage(
          const StatusMessage(status: ProcessStatus.running),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        await cubit.sendMessage('Follow up');

        final usersBeforeDelivery = cubit.state.entries
            .whereType<UserChatEntry>()
            .toList();
        expect(usersBeforeDelivery, hasLength(1));
        expect(usersBeforeDelivery.single.text, 'Rejected prompt');
        expect(mockBridge.sentMessages.last.type, 'input');
        final payload = jsonDecode(
          mockBridge.sentMessages.last.toJson(),
        ) as Map<String, dynamic>;
        final clientMessageId = payload['clientMessageId'] as String;

        mockBridge.emitMessage(
          InputAckMessage(
            sessionId: 's1',
            clientMessageId: clientMessageId,
            queued: true,
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        mockBridge.emitMessage(
          const ConversationQueueMessage(
            sessionId: 's1',
            limit: 1,
            items: [
              QueuedInputItem(
                itemId: 'q1',
                text: 'Follow up',
                createdAt: '2026-04-25T00:00:00.000Z',
              ),
            ],
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        expect(cubit.state.queuedInput?.itemId, 'q1');
        expect(cubit.state.queuedInput?.text, 'Follow up');

        mockBridge.emitMessage(
          const ConversationQueueMessage(sessionId: 's1', limit: 1, items: []),
          sessionId: 's1',
        );
        await Future.microtask(() {});
        mockBridge.emitMessage(
          UserInputMessage(
            text: 'Follow up',
            clientMessageId: clientMessageId,
            // The server can reuse this UUID because the preceding prompt was
            // rejected and never became part of the Codex thread.
            userMessageUuid: 'codex:user-turn:1',
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});
        mockBridge.emitMessage(
          AssistantServerMessage(
            message: AssistantMessage(
              id: 'a-follow-up',
              role: 'assistant',
              content: [TextContent(text: 'I will do that.')],
              model: 'codex',
            ),
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        final entries = cubit.state.entries;
        final deliveredUsers = entries.whereType<UserChatEntry>().toList();
        final assistantIndex = entries.indexWhere(
          (entry) =>
              entry is ServerChatEntry &&
              entry.message is AssistantServerMessage,
        );
        expect(deliveredUsers, hasLength(2));
        expect(deliveredUsers.first.text, 'Rejected prompt');
        expect(deliveredUsers.first.status, MessageStatus.failed);
        expect(deliveredUsers.last.text, 'Follow up');
        expect(deliveredUsers.last.status, MessageStatus.sent);
        expect(deliveredUsers.last.messageUuid, 'codex:user-turn:1');
        expect(entries.indexOf(deliveredUsers.last), lessThan(assistantIndex));
        expect(
          deliveredUsers.where((entry) => entry.text == 'Follow up'),
          hasLength(1),
        );
      },
    );

    test(
      'codex queued input update steer and cancel send client messages',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        await Future.microtask(() {});

        const item = QueuedInputItem(
          itemId: 'q1',
          text: 'Original',
          createdAt: '2026-04-25T00:00:00.000Z',
        );

        cubit.updateQueuedInput(item, 'Edited');
        var payload = jsonDecode(
          mockBridge.sentMessages.last.toJson(),
        ) as Map<String, dynamic>;
        expect(payload['type'], 'update_queued_input');
        expect(payload['itemId'], 'q1');
        expect(payload['text'], 'Edited');

        cubit.steerQueuedInput(item);
        payload = jsonDecode(
          mockBridge.sentMessages.last.toJson(),
        ) as Map<String, dynamic>;
        expect(payload['type'], 'steer_queued_input');
        expect(payload['itemId'], 'q1');

        cubit.cancelQueuedInput(item);
        payload = jsonDecode(
          mockBridge.sentMessages.last.toJson(),
        ) as Map<String, dynamic>;
        expect(payload['type'], 'cancel_queued_input');
        expect(payload['itemId'], 'q1');
      },
    );

    test('Claude ACK before UUID echo keeps one local prompt', () async {
      final cubit = createCubit('s1');
      addTearDown(cubit.close);
      await Future.microtask(() {});
      await cubit.sendMessage('Confirmed prompt');
      final local = cubit.state.entries.whereType<UserChatEntry>().single;
      mockBridge.emitMessage(
        InputAckMessage(
          sessionId: 's1',
          clientMessageId: local.clientMessageId,
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});
      expect(
        cubit.state.entries.whereType<UserChatEntry>().single.status,
        MessageStatus.sent,
      );
      const echo = UserInputMessage(
        text: 'Confirmed prompt',
        userMessageUuid: 'claude-user-1',
      );
      mockBridge.emitMessage(echo, sessionId: 's1');
      await Future.microtask(() {});
      mockBridge.emitMessage(echo, sessionId: 's1');
      await Future.microtask(() {});
      final users = cubit.state.entries.whereType<UserChatEntry>().toList();
      expect(users, hasLength(1));
      expect(users.single.clientMessageId, local.clientMessageId);
      expect(users.single.messageUuid, 'claude-user-1');
      mockBridge.emitMessage(
        const UserInputMessage(
          text: 'Confirmed prompt',
          userMessageUuid: 'claude-user-2',
        ),
        sessionId: 's1',
      );
      await Future.microtask(() {});
      expect(cubit.state.entries.whereType<UserChatEntry>(), hasLength(2));
    });

    test(
      'legacy Bridge echo does not attach a new turn to a rejected UUID',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        await Future.microtask(() {});

        mockBridge.emitMessage(
          const StatusMessage(status: ProcessStatus.idle),
          sessionId: 's1',
        );
        await Future.microtask(() {});
        await cubit.sendMessage('Rejected prompt');
        final rejectedClientMessageId =
            (jsonDecode(mockBridge.sentMessages.last.toJson())
                    as Map<String, dynamic>)['clientMessageId']
                as String;
        mockBridge.emitMessage(
          InputRejectedMessage(
            sessionId: 's1',
            clientMessageId: rejectedClientMessageId,
            reason: 'conflict',
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});
        mockBridge.emitMessage(
          const StatusMessage(status: ProcessStatus.running),
          sessionId: 's1',
        );
        await Future.microtask(() {});
        await cubit.sendMessage('Follow up');

        // Protocol v1 Bridges may omit clientMessageId from user_input.
        mockBridge.emitMessage(
          const UserInputMessage(
            text: 'Follow up',
            userMessageUuid: 'codex:user-turn:1',
          ),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        final users = cubit.state.entries.whereType<UserChatEntry>().toList();
        expect(users, hasLength(2));
        expect(users.first.status, MessageStatus.failed);
        expect(users.last.text, 'Follow up');
        expect(users.last.status, MessageStatus.sent);
      },
    );

    test(
      'legacy echo avoids an ambiguous text match for identical prompts',
      () async {
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        mockBridge.emitMessage(
          const StatusMessage(status: ProcessStatus.idle),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        await cubit.sendMessage('Repeat this prompt');
        await cubit.sendMessage('Repeat this prompt');
        final clientIds = cubit.state.entries
            .whereType<UserChatEntry>()
            .map((entry) => entry.clientMessageId)
            .toList();

        mockBridge.emitMessage(
          const UserInputMessage(text: 'Repeat this prompt'),
          sessionId: 's1',
        );
        await Future.microtask(() {});

        final users = cubit.state.entries.whereType<UserChatEntry>().toList();
        expect(users, hasLength(3));
        expect(users.take(2).map((entry) => entry.clientMessageId), clientIds);
        expect(users.last.clientMessageId, isNull);
      },
    );

    test(
      'offline codex queued input update and cancel mutate local pending input',
      () async {
        mockBridge.connected = false;
        final cubit = createCubit('s1', provider: Provider.codex);
        addTearDown(cubit.close);
        await Future.microtask(() {});

        await cubit.sendMessage('Original offline');
        final item = cubit.state.queuedInput!;
        final clientMessageId = ChatSessionCubit.offlineQueuedClientMessageId(
          item,
        );

        cubit.updateQueuedInput(item, 'Edited offline');
        expect(cubit.state.queuedInput?.text, 'Edited offline');
        expect(mockBridge.updatedOfflineInputs.single, {
          'sessionId': 's1',
          'clientMessageId': clientMessageId,
          'text': 'Edited offline',
          'skills': <Map<String, String>>[],
          'mentions': <Map<String, String>>[],
        });
        expect(
          mockBridge.sentMessages.map((message) => message.type),
          isNot(contains('update_queued_input')),
        );

        cubit.steerQueuedInput(cubit.state.queuedInput!);
        expect(
          mockBridge.sentMessages.map((message) => message.type),
          isNot(contains('steer_queued_input')),
        );

        cubit.cancelQueuedInput(cubit.state.queuedInput!);
        expect(cubit.state.queuedInput, isNull);
        expect(mockBridge.canceledOfflineInputs.single, {
          'sessionId': 's1',
          'clientMessageId': clientMessageId,
        });
      },
    );
  });

  group('StreamingStateCubit', () {
    test('initial state is empty', () {
      expect(streamingCubit.state.text, isEmpty);
      expect(streamingCubit.state.thinking, isEmpty);
      expect(streamingCubit.state.isStreaming, false);
    });

    test('appendText accumulates and sets isStreaming', () {
      streamingCubit.appendText('Hello ');
      streamingCubit.appendText('world');

      expect(streamingCubit.state.text, 'Hello world');
      expect(streamingCubit.state.isStreaming, true);
    });

    test('appendThinking accumulates', () {
      streamingCubit.appendThinking('Thinking...');
      streamingCubit.appendThinking(' more');

      expect(streamingCubit.state.thinking, 'Thinking... more');
    });

    test('reset clears everything', () {
      streamingCubit.appendText('text');
      streamingCubit.appendThinking('think');
      streamingCubit.reset();

      expect(streamingCubit.state.text, isEmpty);
      expect(streamingCubit.state.thinking, isEmpty);
      expect(streamingCubit.state.isStreaming, false);
    });
  });

  group('Permission mode initialization', () {
    test(
      'cubit created with initialPermissionMode reflects it immediately',
      () {
        final cubit = ChatSessionCubit(
          sessionId: 'pm-test',
          bridge: mockBridge,
          streamingCubit: streamingCubit,
          initialPermissionMode: PermissionMode.bypassPermissions,
        );
        addTearDown(cubit.close);

        expect(cubit.state.permissionMode, PermissionMode.bypassPermissions);
      },
    );

    test(
      'cubit created with null initialPermissionMode defaults to defaultMode',
      () {
        final cubit = ChatSessionCubit(
          sessionId: 'pm-null',
          bridge: mockBridge,
          streamingCubit: streamingCubit,
        );
        addTearDown(cubit.close);

        expect(cubit.state.permissionMode, PermissionMode.defaultMode);
      },
    );

    test(
      'session_created message with permissionMode updates cubit state',
      () async {
        final cubit = ChatSessionCubit(
          sessionId: 'pm-update',
          bridge: mockBridge,
          streamingCubit: streamingCubit,
        );
        addTearDown(cubit.close);
        await Future.microtask(() {});

        expect(cubit.state.permissionMode, PermissionMode.defaultMode);

        const sessionCreated = SystemMessage(
          subtype: 'session_created',
          sessionId: 'pm-update',
          permissionMode: 'bypassPermissions',
        );
        mockBridge.emitMessage(sessionCreated, sessionId: 'pm-update');
        await Future.microtask(() {});

        expect(cubit.state.permissionMode, PermissionMode.bypassPermissions);
      },
    );

    test(
      'history message preserves initial permissionMode (does not reset)',
      () async {
        final cubit = ChatSessionCubit(
          sessionId: 'pm-history',
          bridge: mockBridge,
          streamingCubit: streamingCubit,
          initialPermissionMode: PermissionMode.bypassPermissions,
        );
        addTearDown(cubit.close);
        await Future.microtask(() {});

        final historyMsg = HistoryMessage(
          messages: [
            const StatusMessage(status: ProcessStatus.idle),
            AssistantServerMessage(
              message: AssistantMessage(
                id: 'a1',
                role: 'assistant',
                content: [TextContent(text: 'Hello!')],
                model: 'gpt-5-codex',
              ),
            ),
          ],
        );
        mockBridge.emitMessage(historyMsg, sessionId: 'pm-history');
        await Future.microtask(() {});

        expect(cubit.state.permissionMode, PermissionMode.bypassPermissions);
      },
    );

    test('sending a message from idle clears lingering streaming state so prior output never appears below the new prompt', () async {
      final cubit = ChatSessionCubit(
        sessionId: 'agy-stream-order',
        provider: Provider.antigravity,
        bridge: mockBridge,
        streamingCubit: streamingCubit,
      );
      addTearDown(cubit.close);
      await Future.microtask(() {});

      mockBridge.emitMessage(
        const StatusMessage(status: ProcessStatus.idle),
        sessionId: 'agy-stream-order',
      );
      await Future.microtask(() {});

      // Simulate stale streaming text/thinking left in the cubit while idle.
      streamingCubit.appendThinking('stale thinking');
      streamingCubit.appendText('stale reply');
      expect(streamingCubit.state.isStreaming, isTrue);

      final accepted = await cubit.sendMessage('再開');
      expect(accepted, isTrue);
      expect(streamingCubit.state.isStreaming, isFalse);
      expect(streamingCubit.state.text, isEmpty);
      expect(streamingCubit.state.thinking, isEmpty);
      expect(
        cubit.state.entries.last,
        isA<UserChatEntry>().having((e) => e.text, 'text', '再開'),
      );
    });

    test('idle history snapshot clears active streaming buffer from a previous turn', () async {
      final cubit = ChatSessionCubit(
        sessionId: 'agy-history-stream',
        provider: Provider.antigravity,
        bridge: mockBridge,
        streamingCubit: streamingCubit,
      );
      addTearDown(cubit.close);
      await Future.microtask(() {});

      mockBridge.emitMessage(
        const StatusMessage(status: ProcessStatus.running),
        sessionId: 'agy-history-stream',
      );
      mockBridge.emitMessage(
        const ThinkingDeltaMessage(text: 'in-flight thinking'),
        sessionId: 'agy-history-stream',
      );
      mockBridge.emitMessage(
        const StreamDeltaMessage(text: 'in-flight text'),
        sessionId: 'agy-history-stream',
      );
      await Future<void>.delayed(Duration.zero);
      expect(streamingCubit.state.isStreaming, isTrue);

      mockBridge.emitMessage(
        HistoryMessage(
          messages: [
            const UserInputMessage(text: 'first'),
            AssistantServerMessage(
              message: AssistantMessage(
                id: 'a1',
                role: 'assistant',
                content: const [TextContent(text: 'done')],
                model: 'antigravity',
              ),
            ),
            const StatusMessage(status: ProcessStatus.idle),
          ],
        ),
        sessionId: 'agy-history-stream',
      );
      await Future<void>.delayed(Duration.zero);

      expect(streamingCubit.state.isStreaming, isFalse);
      expect(streamingCubit.state.text, isEmpty);
      expect(streamingCubit.state.thinking, isEmpty);
    });

    test('keeps Antigravity user prompt below prior agent/swarm output arriving before input_ack', () async {
      final cubit = ChatSessionCubit(
        sessionId: 'agy-order-before-ack',
        provider: Provider.antigravity,
        bridge: mockBridge,
        streamingCubit: streamingCubit,
      );
      addTearDown(cubit.close);
      await Future.microtask(() {});

      mockBridge.emitMessage(
        const StatusMessage(status: ProcessStatus.idle),
        sessionId: 'agy-order-before-ack',
      );
      await Future<void>.delayed(Duration.zero);

      final accepted = await cubit.sendMessage('次の指示');
      expect(accepted, isTrue);
      final payload = jsonDecode(
        mockBridge.sentMessages.last.toJson(),
      ) as Map<String, dynamic>;
      final clientMessageId = payload['clientMessageId'] as String;

      // Prior flushed assistant output and a swarm board post arrive before
      // the Bridge acknowledges the newly sent user input.
      mockBridge.emitMessage(
        AssistantServerMessage(
          message: AssistantMessage(
            id: 'prior-reply',
            role: 'assistant',
            content: const [TextContent(text: '直前のエージェント出力')],
            model: 'antigravity',
          ),
        ),
        sessionId: 'agy-order-before-ack',
      );
      mockBridge.emitMessage(
        AssistantServerMessage(
          message: AssistantMessage(
            id: 'swarm-post:agy:5',
            role: 'assistant',
            content: const [
              ToolUseContent(
                id: 'swarm-post:agy:5',
                name: 'SwarmPost',
                input: {
                  'seq': 5,
                  'agent': 'ocean-river',
                  'text': '@architect done',
                },
              ),
            ],
            model: 'antigravity',
          ),
        ),
        sessionId: 'agy-order-before-ack',
      );
      await Future<void>.delayed(Duration.zero);

      // User message stays below the earlier agent output even before ack.
      expect(cubit.state.entries, hasLength(3));
      expect(
        cubit.state.entries[0],
        isA<ServerChatEntry>().having(
          (e) => (e.message as AssistantServerMessage).message.id,
          'id',
          'prior-reply',
        ),
      );
      expect(
        cubit.state.entries[1],
        isA<ServerChatEntry>().having(
          (e) => (e.message as AssistantServerMessage).message.id,
          'id',
          'swarm-post:agy:5',
        ),
      );
      expect(
        cubit.state.entries[2],
        isA<UserChatEntry>()
            .having((e) => e.text, 'text', '次の指示')
            .having((e) => e.status, 'status', MessageStatus.sending),
      );

      // Ack promotes the user prompt to sent, still at the bottom; later
      // replies then render below it.
      mockBridge.emitMessage(
        InputAckMessage(
          sessionId: 'agy-order-before-ack',
          clientMessageId: clientMessageId,
          acceptedSeq: 12,
          queued: false,
        ),
        sessionId: 'agy-order-before-ack',
      );
      mockBridge.emitMessage(
        AssistantServerMessage(
          message: AssistantMessage(
            id: 'next-reply',
            role: 'assistant',
            content: const [TextContent(text: '新しい返答')],
            model: 'antigravity',
          ),
        ),
        sessionId: 'agy-order-before-ack',
      );
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.entries, hasLength(4));
      expect(
        cubit.state.entries[2],
        isA<UserChatEntry>()
            .having((e) => e.text, 'text', '次の指示')
            .having((e) => e.status, 'status', MessageStatus.sent),
      );
      expect(
        cubit.state.entries[3],
        isA<ServerChatEntry>().having(
          (e) => (e.message as AssistantServerMessage).message.id,
          'id',
          'next-reply',
        ),
      );
    });

    test('does not insert pending Antigravity prompt above in-flight assistant output while running', () async {
      mockBridge.antigravityQueues = true;
      mockBridge.inputDelivery = true;
      final cubit = ChatSessionCubit(
        sessionId: 'agy-running-order',
        provider: Provider.antigravity,
        bridge: mockBridge,
        streamingCubit: streamingCubit,
      );
      addTearDown(cubit.close);
      await Future.microtask(() {});

      mockBridge.emitMessage(
        const StatusMessage(status: ProcessStatus.running),
        sessionId: 'agy-running-order',
      );
      await Future<void>.delayed(Duration.zero);

      final accepted = await cubit.sendMessage(
        '割り込みメッセージ',
        delivery: InputDelivery.steer,
      );
      expect(accepted, isTrue);
      final payload = jsonDecode(
        mockBridge.sentMessages.last.toJson(),
      ) as Map<String, dynamic>;
      final clientMessageId = payload['clientMessageId'] as String;

      // In-flight assistant message arrives before input_ack.
      mockBridge.emitMessage(
        AssistantServerMessage(
          message: AssistantMessage(
            id: 'in-flight-assistant',
            role: 'assistant',
            content: const [TextContent(text: '進行中の出力')],
            model: 'antigravity',
          ),
        ),
        sessionId: 'agy-running-order',
      );
      await Future<void>.delayed(Duration.zero);

      // Must NOT have inserted the user message above the in-flight assistant.
      expect(cubit.state.entries, hasLength(1));
      expect(
        (cubit.state.entries.single as ServerChatEntry).message,
        isA<AssistantServerMessage>(),
      );

      // When ack arrives, the steered message appends below the prior output.
      mockBridge.emitMessage(
        InputAckMessage(
          sessionId: 'agy-running-order',
          clientMessageId: clientMessageId,
          acceptedSeq: 20,
          queued: false,
        ),
        sessionId: 'agy-running-order',
      );
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.entries, hasLength(2));
      expect(
        (cubit.state.entries[0] as ServerChatEntry).message,
        isA<AssistantServerMessage>(),
      );
      expect(
        cubit.state.entries[1],
        isA<UserChatEntry>().having((e) => e.text, 'text', '割り込みメッセージ'),
      );
    });

    test('keeps repeated identical prompt at the bottom when history reconciles against replayed UUID', () async {
      final cubit = ChatSessionCubit(
        sessionId: 'agy-repeat-text',
        provider: Provider.antigravity,
        bridge: mockBridge,
        streamingCubit: streamingCubit,
      );
      addTearDown(cubit.close);
      await Future.microtask(() {});

      final historyMessages = <ServerMessage>[
        const UserInputMessage(
          text: '続けて',
          userMessageUuid: 'antigravity:replay:1',
        ),
        AssistantServerMessage(
          message: AssistantMessage(
            id: 'a1',
            role: 'assistant',
            content: const [TextContent(text: '了解しました')],
            model: 'antigravity',
          ),
        ),
        const StatusMessage(status: ProcessStatus.idle),
      ];
      mockBridge.emitMessage(
        HistoryMessage(messages: historyMessages),
        sessionId: 'agy-repeat-text',
      );
      await Future<void>.delayed(Duration.zero);

      final accepted = await cubit.sendMessage('続けて');
      expect(accepted, isTrue);

      // Stale history snapshot without the new turn arrives.
      mockBridge.emitMessage(
        HistoryMessage(messages: historyMessages),
        sessionId: 'agy-repeat-text',
      );
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.entries, hasLength(3));
      expect(
        cubit.state.entries[0],
        isA<UserChatEntry>().having(
          (e) => e.messageUuid,
          'messageUuid',
          'antigravity:replay:1',
        ),
      );
      expect(cubit.state.entries[1], isA<ServerChatEntry>());
      expect(
        cubit.state.entries[2],
        isA<UserChatEntry>()
            .having((e) => e.text, 'text', '続けて')
            .having((e) => e.messageUuid, 'messageUuid', isNull),
      );
    });
  });

  group('updateRecentPeekedFiles', () {
    test('moves reopened file to front without duplication', () {
      final updated = updateRecentPeekedFiles([
        'lib/main.dart',
        'lib/app.dart',
        'README.md',
      ], 'lib/app.dart');

      expect(updated, ['lib/app.dart', 'lib/main.dart', 'README.md']);
    });

    test('caps history at ten items', () {
      final updated = updateRecentPeekedFiles(
        List.generate(10, (i) => 'lib/file_$i.dart'),
        'lib/new.dart',
      );

      expect(updated.length, 10);
      expect(updated.first, 'lib/new.dart');
      expect(updated.last, 'lib/file_8.dart');
    });
  });
}
