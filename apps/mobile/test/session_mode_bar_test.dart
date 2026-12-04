import 'dart:async';
import 'dart:convert';

import 'package:ccpocket/l10n/app_localizations.dart';
import 'package:ccpocket/l10n/app_localizations_delegates.dart';
import 'package:ccpocket/features/chat_session/state/chat_session_cubit.dart';
import 'package:ccpocket/features/chat_session/state/streaming_state_cubit.dart';
import 'package:ccpocket/features/chat_session/widgets/session_mode_bar.dart';
import 'package:ccpocket/features/chat_session/widgets/codex_settings_sheet.dart';
import 'package:ccpocket/models/messages.dart';
import 'package:ccpocket/services/bridge_service.dart';
import 'package:ccpocket/theme/app_theme.dart';
import 'package:ccpocket/theme/provider_style.dart';
import 'package:ccpocket/widgets/claude_settings_panel.dart';
import 'package:ccpocket/widgets/codex_effort_slider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _MockBridgeService extends BridgeService {
  final _messageController = StreamController<ServerMessage>.broadcast();
  final _taggedController =
      StreamController<(ServerMessage, String?)>.broadcast();
  final _connectionController =
      StreamController<BridgeConnectionState>.broadcast();
  final _sessionListController =
      StreamController<List<SessionInfo>>.broadcast();
  final sentMessages = <ClientMessage>[];
  List<String> availableCodexModels = const [];
  Map<String, List<String>> availableCodexReasoningEfforts = const {};
  Map<String, List<String>> availableCodexServiceTiers = const {};
  Map<String, List<CodexSpeed>> availableCodexServiceTierMetadata = const {};
  bool supportsExtendedTiers = false;
  bool claudeSessionSettings = false;
  List<ClaudeModelOption> availableClaudeModelOptions = const [];
  Map<String, List<String>> availableClaudeModelEfforts = const {};

  @override
  bool get supportsClaudeSessionSettings => claudeSessionSettings;

  @override
  List<ClaudeModelOption> get claudeModelOptions => availableClaudeModelOptions;

  @override
  List<String> get claudeModels => [
    for (final option in availableClaudeModelOptions) option.value,
  ];

  @override
  Map<String, List<String>> get claudeModelEfforts =>
      availableClaudeModelEfforts;

  @override
  List<String> get codexModels => availableCodexModels;

  @override
  Map<String, List<String>> get codexModelReasoningEfforts =>
      availableCodexReasoningEfforts;

  @override
  Map<String, List<String>> get codexModelServiceTiers =>
      availableCodexServiceTiers;
  @override
  Map<String, List<CodexSpeed>> get codexModelServiceTierMetadata =>
      availableCodexServiceTierMetadata;
  @override
  bool get supportsCodexServiceTiers => supportsExtendedTiers;
  @override
  Stream<BridgeConnectionState> get connectionStatus =>
      _connectionController.stream;
  @override
  Stream<List<SessionInfo>> get sessionList => _sessionListController.stream;

  void notifyConnectionChanged() =>
      _connectionController.add(BridgeConnectionState.disconnected);

  void emitMessage(ServerMessage msg, {String? sessionId}) {
    if (msg is SessionListMessage) {
      _sessionListController.add(msg.sessions);
      return;
    }
    _taggedController.add((msg, sessionId));
    _messageController.add(msg);
  }

  @override
  Stream<ServerMessage> get messages => _messageController.stream;

  @override
  Stream<ServerMessage> messagesForSession(String sessionId) {
    return _taggedController.stream
        .where((pair) => pair.$2 == null || pair.$2 == sessionId)
        .map((pair) => pair.$1);
  }

  @override
  void send(ClientMessage message) {
    sentMessages.add(message);
    final payload = _decode(message);
    if (payload['type'] == 'set_codex_model') {
      emitMessage(
        SystemMessage(
          subtype: 'set_codex_model',
          provider: 'codex',
          model: payload['model'] as String?,
          modelReasoningEffort: payload['modelReasoningEffort'] as String?,
        ),
        sessionId: payload['sessionId'] as String?,
      );
    }
  }

  @override
  void interrupt(String sessionId, {bool retract = false}) {}

  @override
  void stopSession(String sessionId) {}

  @override
  void requestFileList(String projectPath) {}

  @override
  void requestSessionList() {}

  @override
  void requestSessionHistory(String sessionId) {}

  @override
  void dispose() {
    _messageController.close();
    _taggedController.close();
    _connectionController.close();
    _sessionListController.close();
    super.dispose();
  }
}

/// A state icon of the bar, found by its tooltip. On desktop the tooltip also
/// carries the shortcut, so only the start is matched.
Finder _stateIcon(String tooltip) => find.byWidgetPredicate(
  (widget) =>
      widget is Tooltip &&
      (widget.message ?? widget.richMessage?.toPlainText() ?? '').startsWith(
        tooltip,
      ),
);

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('session_mode_bar_button')));
  await tester.pumpAndSettle();
}

/// Opens the settings sheet from the bar, then the picker of one of its rows.
Future<void> _openSettingsRow(WidgetTester tester, String rowKey) async {
  await _openSettings(tester);
  final row = find.byKey(ValueKey(rowKey));
  await tester.ensureVisible(row);
  await tester.pumpAndSettle();
  await tester.tap(row);
  await tester.pumpAndSettle();
}

Widget _wrap(
  ChatSessionCubit cubit, {
  bool showExtendedCodexEfforts = false,
  Future<void> Function()? onBeforeRestart,
  ThemeData? theme,
}) {
  return MaterialApp(
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    theme: theme ?? AppTheme.darkTheme,
    home: Scaffold(
      body: BlocProvider<ChatSessionCubit>.value(
        value: cubit,
        child: SessionModeBar(
          onBeforeRestart: onBeforeRestart,
          showExtendedCodexEfforts: showExtendedCodexEfforts,
        ),
      ),
    ),
  );
}

Map<String, dynamic> _decode(ClientMessage message) =>
    jsonDecode(message.toJson()) as Map<String, dynamic>;

void main() {
  late _MockBridgeService bridge;
  late StreamingStateCubit streamingCubit;
  late ChatSessionCubit cubit;

  setUp(() async {
    bridge = _MockBridgeService();
    streamingCubit = StreamingStateCubit();
    cubit = ChatSessionCubit(
      sessionId: 'codex-session',
      provider: Provider.codex,
      bridge: bridge,
      streamingCubit: streamingCubit,
    );
    await Future<void>.microtask(() {});
  });

  tearDown(() async {
    await cubit.close();
    await streamingCubit.close();
    bridge.dispose();
  });

  test('Codex Effort slider caps at Extra High unless extended', () {
    const available = [
      ReasoningEffort.low,
      ReasoningEffort.medium,
      ReasoningEffort.high,
      ReasoningEffort.xhigh,
      ReasoningEffort.max,
      ReasoningEffort.ultra,
    ];

    expect(codexQuickEfforts(available).last, ReasoningEffort.xhigh);
    expect(
      codexQuickEfforts(available, includeExtended: true),
      containsAllInOrder([ReasoningEffort.max, ReasoningEffort.ultra]),
    );
  });

  testWidgets('extended Codex Effort slider can select Ultra', (tester) async {
    bridge.availableCodexModels = const ['gpt-5.6-sol'];
    bridge.availableCodexReasoningEfforts = const {
      'gpt-5.6-sol': ['low', 'medium', 'high', 'xhigh', 'max', 'ultra'],
    };

    await tester.pumpWidget(_wrap(cubit, showExtendedCodexEfforts: true));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('5.6 Sol High'));
    await tester.pumpAndSettle();

    final slider = find.byKey(const ValueKey('codex_effort_slider'));
    final sliderRect = tester.getRect(slider);
    await tester.tapAt(Offset(sliderRect.right - 8, sliderRect.center.dy));
    await tester.pumpAndSettle();

    expect(cubit.state.codexModelReasoningEffort, ReasoningEffort.ultra);
    expect(
      _decode(bridge.sentMessages.last),
      containsPair('modelReasoningEffort', 'ultra'),
    );
  });

  testWidgets('codex settings header fits narrow layouts with large text', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(280, 600),
            textScaler: TextScaler.linear(3),
          ),
          child: Scaffold(
            body: SizedBox(
              width: 280,
              child: CodexSettingsPanel(
                modelLabel: codexModelDisplayName(
                  'gpt-a-very-long-future-model-name',
                ),
                effortLabel: ReasoningEffort.fromValue(
                  'a-very-long-future-effort-name',
                ).label,
                speed: CodexSpeed.standard,
                supportsFast: false,
                onSpeedChanged: (_) {},
                speedButtonKey: 'speed',
                showAdvanced: false,
                advancedLabel: 'Advanced',
                toggleButtonKey: 'advanced',
                onToggleMode: () {},
                quickPanelKey: 'quick-panel',
                advancedPanelKey: 'advanced-panel',
                modelLabelKey: 'model-label',
                effortLabelKey: 'effort-label',
                quickChild: const SizedBox(height: 32),
                advancedChild: const SizedBox(height: 96),
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('effort-label'))).overflow,
      TextOverflow.ellipsis,
    );
  });

  testWidgets('claude keeps permission and sandbox grouped', (tester) async {
    final claudeCubit = ChatSessionCubit(
      sessionId: 'claude-session',
      provider: Provider.claude,
      bridge: bridge,
      streamingCubit: streamingCubit,
    );
    addTearDown(claudeCubit.close);

    bridge.emitMessage(
      const SystemMessage(
        subtype: 'set_permission_mode',
        provider: 'claude',
        permissionMode: 'plan',
      ),
      sessionId: 'claude-session',
    );
    bridge.emitMessage(
      const StatusMessage(status: ProcessStatus.running),
      sessionId: 'claude-session',
    );

    await tester.pumpWidget(_wrap(claudeCubit));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(PlanModeChip), findsNothing);
    expect(_stateIcon('Permission: Plan'), findsOneWidget);
    expect(find.byType(PermissionModeChip), findsOneWidget);
    expect(_stateIcon('Sandbox: Standard'), findsOneWidget);
    // No label text, and one arrow for the whole bar.
    expect(find.text('Plan'), findsNothing);
    expect(find.byIcon(Icons.arrow_drop_down), findsOneWidget);
    expect(
      tester.getCenter(find.byType(PermissionModeChip)).dx,
      lessThan(tester.getCenter(find.byType(SandboxModeChip)).dx),
    );
  });

  group('antigravity mode bar', () {
    late ChatSessionCubit antigravityCubit;

    SystemMessage settings({
      String model = 'gemini-3.8-flash-high',
      String permissionMode = 'default',
      List<String> permissionModes = const ['default', 'acceptEdits', 'plan'],
      String subtype = 'antigravity_settings',
    }) => ServerMessage.fromJson({
      'type': 'system',
      'subtype': subtype,
      'sessionId': 'antigravity-session',
      'provider': 'antigravity',
      'model': model,
      'permissionMode': permissionMode,
      'antigravity': {
        'model': model,
        'models': [
          {'id': 'gemini-3.8-flash-high', 'name': 'Gemini 3.8 Flash (High)'},
          {'id': 'gemini-3.1-pro-low', 'name': 'Gemini 3.1 Pro (Low)'},
        ],
        'permissionMode': permissionMode,
        'permissionModes': permissionModes,
        'authMode': 'api_key',
      },
    }) as SystemMessage;

    Future<void> pumpBar(WidgetTester tester, SystemMessage message) async {
      antigravityCubit = ChatSessionCubit(
        sessionId: 'antigravity-session',
        provider: Provider.antigravity,
        bridge: bridge,
        streamingCubit: streamingCubit,
      );
      addTearDown(antigravityCubit.close);
      // The Claude chip must stay hidden even on a Bridge that supports it.
      bridge.claudeSessionSettings = true;
      bridge.emitMessage(message, sessionId: 'antigravity-session');
      await tester.pumpWidget(_wrap(antigravityCubit));
      await tester.pump(const Duration(milliseconds: 100));
      bridge.sentMessages.clear();
    }

    testWidgets('shows the model and mode without Claude or Codex chips', (
      tester,
    ) async {
      await pumpBar(tester, settings(subtype: 'init'));

      expect(find.text('Gemini 3.8 Flash (High)'), findsOneWidget);
      expect(find.byType(PermissionModeChip), findsOneWidget);
      expect(find.byType(SandboxModeChip), findsNothing);
      expect(find.byType(ClaudeModelChip), findsNothing);
      expect(find.byType(CodexModelChip), findsNothing);
      expect(find.byType(PlanModeChip), findsNothing);
    });

    testWidgets('marks the tool beside the model name', (tester) async {
      await pumpBar(tester, settings(subtype: 'init'));

      final mark = find.descendant(
        of: find.byType(AntigravityModelChip),
        matching: find.byType(ProviderIcon),
      );
      expect(tester.widget<ProviderIcon>(mark).provider, Provider.antigravity);
      expect(tester.widget<ProviderIcon>(mark).color, antigravityAccentDark);
      expect(
        tester.widget<Text>(find.text('Gemini 3.8 Flash (High)')).style?.color,
        antigravityAccentDark,
      );
      expect(find.byType(ProviderIcon), findsOneWidget);
    });

    testWidgets('marks the tool and offers the mode when no model is known', (
      tester,
    ) async {
      antigravityCubit = ChatSessionCubit(
        sessionId: 'antigravity-session',
        provider: Provider.antigravity,
        bridge: bridge,
        streamingCubit: streamingCubit,
      );
      addTearDown(antigravityCubit.close);
      await tester.pumpWidget(_wrap(antigravityCubit));

      expect(find.byType(AntigravityModelChip), findsNothing);
      expect(
        tester.widget<ProviderIcon>(find.byType(ProviderIcon)).provider,
        Provider.antigravity,
      );
      expect(find.byType(PermissionModeChip), findsOneWidget);

      await _openSettings(tester);
      expect(
        find.byKey(const ValueKey('session_settings_permission_row')),
        findsOneWidget,
      );
      expect(find.byType(AntigravityModelSheet), findsNothing);
    });

    testWidgets('a starting session shows what was asked for, not yet '
        'changeable', (tester) async {
      antigravityCubit = ChatSessionCubit(
        sessionId: 'antigravity-session',
        provider: Provider.antigravity,
        bridge: bridge,
        streamingCubit: streamingCubit,
        initialPermissionMode: PermissionMode.auto,
        initialAntigravitySettings: settings(
          permissionMode: 'auto',
          permissionModes: const ['default', 'auto', 'plan'],
        ).antigravity,
      );
      addTearDown(antigravityCubit.close);
      await tester.pumpWidget(_wrap(antigravityCubit));

      expect(find.text('Gemini 3.8 Flash (High)'), findsOneWidget);
      expect(_stateIcon('Permission: Auto'), findsOneWidget);

      // The agent takes no model change yet, so the sheet offers the mode
      // alone.
      await _openSettings(tester);
      expect(find.byType(AntigravityModelSheet), findsNothing);
      expect(
        find.byKey(const ValueKey('antigravity_model_list')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('session_settings_permission_row')),
        findsOneWidget,
      );
    });

    testWidgets('offers only the modes the account supports', (tester) async {
      await pumpBar(tester, settings());

      await _openSettingsRow(tester, 'session_settings_permission_row');

      expect(
        find.byKey(const ValueKey('permission_mode_option_default')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('permission_mode_option_acceptEdits')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('permission_mode_option_plan')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('permission_mode_option_auto')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('permission_mode_option_bypassPermissions')),
        findsNothing,
      );
    });

    testWidgets('auto and bypass are offered when the Bridge lists them', (
      tester,
    ) async {
      await pumpBar(
        tester,
        settings(
          permissionModes: const [
            'default',
            'acceptEdits',
            'auto',
            'plan',
            'bypassPermissions',
          ],
        ),
      );

      await _openSettingsRow(tester, 'session_settings_permission_row');

      expect(
        find.byKey(const ValueKey('permission_mode_option_auto')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('permission_mode_option_bypassPermissions')),
        findsOneWidget,
      );
    });

    testWidgets('families and thinking levels replace the flat model list', (
      tester,
    ) async {
      await pumpBar(
        tester,
        ServerMessage.fromJson({
          'type': 'system',
          'subtype': 'antigravity_settings',
          'sessionId': 'antigravity-session',
          'provider': 'antigravity',
          'antigravity': {
            'model': 'gemini-3.8-flash-high',
            'models': [
              {
                'id': 'gemini-3.8-flash-high',
                'name': 'Gemini 3.8 Flash (High)',
              },
            ],
            'baseModel': 'gemini-3.8-flash',
            'modelOptions': [
              {
                'id': 'gemini-3.8-flash',
                'name': 'Gemini 3.8 Flash',
                'thoughtLevels': ['high', 'medium', 'low'],
              },
              {
                'id': 'gemini-3.1-pro',
                'name': 'Gemini 3.1 Pro',
                'thoughtLevels': ['high', 'low'],
              },
            ],
            'thoughtLevel': 'high',
            'thoughtLevels': ['low', 'medium', 'high'],
            'permissionMode': 'default',
            'permissionModes': ['default'],
          },
        }) as SystemMessage,
      );

      expect(find.text('Gemini 3.8 Flash · High'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('antigravity_model_chip')));
      await tester.pumpAndSettle();

      // Slider has 3 sorted levels: low (0), medium (1), high (2).
      final sliderFinder = find.byKey(
        const ValueKey('antigravity_settings_effort_slider'),
      );
      expect(sliderFinder, findsOneWidget);
      await tester.tap(sliderFinder);
      await tester.pumpAndSettle();
      expect(_decode(bridge.sentMessages.single), {
        'type': 'set_antigravity_settings',
        'sessionId': 'antigravity-session',
        'thoughtLevel': 'medium',
      });

      // The sheet stays open; picking a family updates the slider to that
      // family's levels.
      await tester.tap(
        find.byKey(const ValueKey('antigravity_settings_model_label_button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('antigravity_model_option_gemini-3.1-pro')),
      );
      await tester.pumpAndSettle();
      expect(_decode(bridge.sentMessages.last), {
        'type': 'set_antigravity_settings',
        'sessionId': 'antigravity-session',
        'model': 'gemini-3.1-pro',
      });
      final updatedSlider = tester.widget<Slider>(sliderFinder);
      expect(updatedSlider.max, 1.0);
      // Advanced effort picker shows only Pro's levels (low, high — no medium).
      await tester.tap(
        find.byKey(const ValueKey('antigravity_settings_advanced')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('antigravity_settings_effort_row')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('antigravity_thought_level_medium')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('antigravity_thought_level_low')),
        findsOneWidget,
      );
    });

    testWidgets('selecting a mode applies it without a restart dialog', (
      tester,
    ) async {
      await pumpBar(tester, settings());

      await _openSettingsRow(tester, 'session_settings_permission_row');
      await tester.tap(
        find.byKey(const ValueKey('permission_mode_option_plan')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(_decode(bridge.sentMessages.single), {
        'type': 'set_permission_mode',
        'mode': 'plan',
        'sessionId': 'antigravity-session',
      });
      expect(antigravityCubit.state.permissionMode, PermissionMode.plan);
      // The settings sheet is still open and shows the new mode.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('session_settings_permission_row')),
          matching: find.text(PermissionMode.plan.label),
        ),
        findsOneWidget,
      );
      expect(_stateIcon('Permission: Plan'), findsOneWidget);
    });

    testWidgets('on desktop a number key applies the mode at once', (
      tester,
    ) async {
      await pumpBar(tester, settings());

      await _openSettingsRow(tester, 'session_settings_permission_row');
      expect(find.byKey(const ValueKey('desktop_palette')), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('desktop_palette')), findsNothing);
      expect(find.byType(AlertDialog), findsNothing);
      expect(_decode(bridge.sentMessages.single)['mode'], 'plan');
    });

    testWidgets('a rejected mode returns to the previous one', (tester) async {
      await pumpBar(
        tester,
        settings(permissionModes: const ['default', 'acceptEdits', 'auto']),
      );

      antigravityCubit.setPermissionMode(PermissionMode.auto);
      expect(antigravityCubit.state.permissionMode, PermissionMode.auto);
      bridge.emitMessage(
        const ErrorMessage(
          message: 'Auto mode is unavailable in this environment.',
          errorCode: 'auto_mode_unavailable',
        ),
        sessionId: 'antigravity-session',
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(antigravityCubit.state.permissionMode, PermissionMode.defaultMode);
      expect(_stateIcon('Permission: Default'), findsOneWidget);
    });

    testWidgets('model chip lists the models and sends set_antigravity_model', (
      tester,
    ) async {
      await pumpBar(tester, settings());

      await tester.tap(find.byKey(const ValueKey('antigravity_model_chip')));
      await tester.pumpAndSettle();
      expect(find.text('Gemini 3.1 Pro (Low)'), findsOneWidget);
      await tester.tap(
        find.byKey(
          const ValueKey('antigravity_model_option_gemini-3.1-pro-low'),
        ),
      );
      await tester.pumpAndSettle();

      expect(_decode(bridge.sentMessages.single), {
        'type': 'set_antigravity_model',
        'sessionId': 'antigravity-session',
        'model': 'gemini-3.1-pro-low',
      });
      // Shown optimistically until the Bridge confirms.
      expect(find.text('Gemini 3.1 Pro (Low)'), findsOneWidget);
    });

    testWidgets('a rejected model switch shows the model still in use', (
      tester,
    ) async {
      await pumpBar(tester, settings());

      antigravityCubit.setAntigravityModel('gemini-3.1-pro-low');
      bridge.emitMessage(
        const ErrorMessage(
          message: 'Failed to switch model: nope',
          errorCode: 'set_antigravity_model_rejected',
        ),
        sessionId: 'antigravity-session',
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        antigravityCubit.state.antigravitySettings?.model,
        'gemini-3.8-flash-high',
      );
      expect(find.text('Gemini 3.8 Flash (High)'), findsOneWidget);
    });

    testWidgets('follows settings pushed by the Bridge', (tester) async {
      await pumpBar(tester, settings());

      bridge.emitMessage(
        settings(model: 'gemini-3.1-pro-low', permissionMode: 'acceptEdits'),
        sessionId: 'antigravity-session',
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Gemini 3.1 Pro (Low)'), findsOneWidget);
      expect(_stateIcon('Permission: Edits'), findsOneWidget);
    });
  });

  group('claude model settings', () {
    late ChatSessionCubit claudeCubit;

    setUp(() {
      bridge.claudeSessionSettings = true;
      bridge.availableClaudeModelOptions = const [
        ClaudeModelOption(value: 'default', displayName: 'Default'),
        ClaudeModelOption(
          value: 'opus',
          displayName: 'Opus',
          supportsFastMode: true,
        ),
        ClaudeModelOption(value: 'haiku', displayName: 'Haiku'),
      ];
      bridge.availableClaudeModelEfforts = const {
        'default': ['low', 'medium', 'high', 'xhigh', 'max'],
        'opus': ['low', 'medium', 'high', 'xhigh', 'max'],
        'haiku': [],
      };
      claudeCubit = ChatSessionCubit(
        sessionId: 'claude-settings',
        provider: Provider.claude,
        bridge: bridge,
        streamingCubit: streamingCubit,
      );
    });

    tearDown(() => claudeCubit.close());

    Future<void> pumpWithSettings(WidgetTester tester) async {
      bridge.emitMessage(
        const SystemMessage(
          subtype: 'claude_settings',
          provider: 'claude',
          model: 'opus',
          effort: 'high',
          fastMode: false,
        ),
        sessionId: 'claude-settings',
      );
      await tester.pumpWidget(_wrap(claudeCubit));
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets('shows the current model and effort', (tester) async {
      await pumpWithSettings(tester);
      expect(find.text('Opus High'), findsOneWidget);
    });

    testWidgets('a default snapshot clears the previous model and effort', (
      tester,
    ) async {
      await pumpWithSettings(tester);
      bridge.emitMessage(
        const SystemMessage(
          subtype: 'claude_settings',
          provider: 'claude',
          fastMode: false,
        ),
        sessionId: 'claude-settings',
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(claudeCubit.state.claudeModel, isNull);
      expect(claudeCubit.state.claudeEffort, isNull);
    });

    testWidgets('is hidden when the Bridge cannot change settings', (
      tester,
    ) async {
      bridge.claudeSessionSettings = false;
      await pumpWithSettings(tester);
      expect(find.byKey(const ValueKey('claude_model_chip')), findsNothing);
      expect(find.byType(ProviderIcon), findsOneWidget);

      // The bar still opens the run settings.
      await _openSettings(tester);
      expect(find.byType(ClaudeSettingsSheet), findsNothing);
      expect(
        find.byKey(const ValueKey('session_settings_permission_row')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('session_settings_sandbox_row')),
        findsOneWidget,
      );
    });

    testWidgets('effort slider sends set_claude_settings', (tester) async {
      await pumpWithSettings(tester);
      await tester.tap(find.byKey(const ValueKey('claude_model_chip')));
      await tester.pumpAndSettle();

      final slider = find.byKey(
        const ValueKey('claude_settings_effort_slider'),
      );
      expect(slider, findsOneWidget);
      final rect = tester.getRect(slider);
      // Five levels: drag to the right end selects Max.
      await tester.tapAt(Offset(rect.right - 14, rect.center.dy));
      await tester.pumpAndSettle();

      expect(claudeCubit.state.claudeEffort, ClaudeEffort.max);
      expect(_decode(bridge.sentMessages.last), {
        'type': 'set_claude_settings',
        'sessionId': 'claude-settings',
        'effort': 'max',
      });
    });

    testWidgets('fast mode toggles for supported models', (tester) async {
      await pumpWithSettings(tester);
      await tester.tap(find.byKey(const ValueKey('claude_model_chip')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('claude_settings_speed_button')),
      );
      await tester.pumpAndSettle();

      expect(claudeCubit.state.claudeFastMode, isTrue);
      expect(_decode(bridge.sentMessages.last), {
        'type': 'set_claude_settings',
        'sessionId': 'claude-settings',
        'fastMode': true,
      });
    });

    testWidgets('switching to a model without fast mode turns it off', (
      tester,
    ) async {
      bridge.emitMessage(
        const SystemMessage(
          subtype: 'claude_settings',
          provider: 'claude',
          model: 'opus',
          effort: 'high',
          fastMode: true,
        ),
        sessionId: 'claude-settings',
      );
      await tester.pumpWidget(_wrap(claudeCubit));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.byKey(const ValueKey('claude_model_chip')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('claude_settings_advanced')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('claude_settings_model_row')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('claude_settings_model_haiku_option')),
      );
      await tester.pumpAndSettle();

      expect(claudeCubit.state.claudeModel, 'haiku');
      expect(claudeCubit.state.claudeFastMode, isFalse);
      expect(_decode(bridge.sentMessages.last), {
        'type': 'set_claude_settings',
        'sessionId': 'claude-settings',
        'model': 'haiku',
        'effort': 'high',
        'fastMode': false,
      });
    });

    testWidgets('tapping the model name opens the model picker', (
      tester,
    ) async {
      await pumpWithSettings(tester);
      await tester.tap(find.byKey(const ValueKey('claude_model_chip')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('claude_settings_model_label')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('claude_settings_model_haiku_option')),
      );
      await tester.pumpAndSettle();

      expect(claudeCubit.state.claudeModel, 'haiku');
      expect(
        find.byKey(const ValueKey('claude_settings_quick_panel')),
        findsOneWidget,
      );
    });

    Switch ultracodeSwitch(WidgetTester tester) => tester.widget<Switch>(
      find.descendant(
        of: find.byKey(const ValueKey('claude_settings_ultracode_switch')),
        matching: find.byType(Switch),
      ),
    );

    testWidgets('ultracode toggle sends the current effort with it', (
      tester,
    ) async {
      await pumpWithSettings(tester);
      await tester.tap(find.byKey(const ValueKey('claude_model_chip')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('claude_settings_ultracode_switch')),
      );
      await tester.pumpAndSettle();

      expect(claudeCubit.state.claudeUltracode, isTrue);
      expect(_decode(bridge.sentMessages.last), {
        'type': 'set_claude_settings',
        'sessionId': 'claude-settings',
        'effort': 'high',
        'ultracode': true,
      });
      expect(ultracodeSwitch(tester).value, isTrue);
      expect(
        find.byKey(const ValueKey('claude_ultracode_indicator')),
        findsOneWidget,
      );
    });

    testWidgets('the open sheet follows a snapshot that rejects ultracode', (
      tester,
    ) async {
      await pumpWithSettings(tester);
      await tester.tap(find.byKey(const ValueKey('claude_model_chip')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('claude_settings_ultracode_switch')),
      );
      await tester.pumpAndSettle();
      expect(ultracodeSwitch(tester).value, isTrue);

      // A Bridge without ultracode support (or a rejection) replies with a
      // snapshot that has no ultracode.
      bridge.emitMessage(
        const SystemMessage(
          subtype: 'claude_settings',
          provider: 'claude',
          model: 'opus',
          effort: 'high',
          fastMode: false,
        ),
        sessionId: 'claude-settings',
      );
      // The cubit's stream was created outside the fake-async test zone.
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();

      expect(claudeCubit.state.claudeUltracode, isFalse);
      expect(ultracodeSwitch(tester).value, isFalse);
    });
  });

  testWidgets('claude auto permission mode is shown as Auto', (tester) async {
    final claudeCubit = ChatSessionCubit(
      sessionId: 'claude-auto-session',
      provider: Provider.claude,
      bridge: bridge,
      streamingCubit: streamingCubit,
      initialPermissionMode: PermissionMode.auto,
    );

    await tester.pumpWidget(_wrap(claudeCubit));
    await tester.pump(const Duration(milliseconds: 100));

    expect(_stateIcon('Permission: Auto'), findsOneWidget);
    expect(find.text('Auto'), findsNothing);
    expect(find.byIcon(Icons.auto_mode_outlined), findsOneWidget);

    await claudeCubit.close();
  });

  testWidgets('claude permission menu scrolls on short landscape screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(874, 402);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final claudeCubit = ChatSessionCubit(
      sessionId: 'claude-landscape-session',
      provider: Provider.claude,
      bridge: bridge,
      streamingCubit: streamingCubit,
    );

    await tester.pumpWidget(_wrap(claudeCubit));
    await tester.pump(const Duration(milliseconds: 100));
    await _openSettingsRow(tester, 'session_settings_permission_row');

    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.text('Bypass All'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Bypass All'), findsOneWidget);

    await claudeCubit.close();
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('codex renders chips in Plan, Permissions order', (tester) async {
    await tester.pumpWidget(_wrap(cubit));
    await tester.pump(const Duration(milliseconds: 100));

    final model = tester.getCenter(find.byType(CodexModelChip)).dx;
    final plan = tester.getCenter(_stateIcon('Plan Off')).dx;
    final permissions = tester.getCenter(_stateIcon('Permissions: Default')).dx;

    expect(model, lessThan(plan));
    expect(plan, lessThan(permissions));
    expect(find.byIcon(Icons.arrow_drop_down), findsOneWidget);
    expect(find.text('Sandbox'), findsNothing);
  });

  testWidgets('codex model chip shows effective reasoning effort', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(cubit));
    await tester.pump(const Duration(milliseconds: 100));

    expect(cubit.state.codexModelReasoningEffort, isNull);
    expect(find.text('5.5 High'), findsOneWidget);
  });

  testWidgets('codex model menu supports GPT-5.6 max and ultra efforts', (
    tester,
  ) async {
    bridge.availableCodexModels = const ['gpt-5.6-sol'];
    bridge.availableCodexReasoningEfforts = const {
      'gpt-5.6-sol': ['low', 'medium', 'high', 'xhigh', 'max', 'ultra'],
    };

    await tester.pumpWidget(_wrap(cubit));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('5.6 Sol High'), findsOneWidget);
    await tester.tap(find.text('5.6 Sol High'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('codex_settings_model_label')),
          )
          .data,
      '5.6 Sol',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('codex_settings_effort_label')),
          )
          .data,
      'High',
    );
    expect(find.text('Ultra'), findsNothing);
    expect(find.byKey(const ValueKey('codex_effort_slider')), findsOneWidget);
    final modeButton = find.byKey(const ValueKey('codex_settings_advanced'));
    expect(
      find.descendant(
        of: modeButton,
        matching: find.byIcon(Icons.tune_rounded),
      ),
      findsOneWidget,
    );
    final headerY = tester
        .getCenter(find.byKey(const ValueKey('codex_speed_button')))
        .dy;
    for (final key in const [
      'codex_settings_model_label',
      'codex_settings_effort_label',
      'codex_settings_advanced',
    ]) {
      expect(
        tester.getCenter(find.byKey(ValueKey(key))).dy,
        closeTo(headerY, 1),
      );
    }
    // The model name is a button with a dropdown arrow.
    final modelBounds = tester.getRect(
      find.byKey(const ValueKey('codex_settings_model_label_button')),
    );
    final effortBounds = tester.getRect(
      find.byKey(const ValueKey('codex_settings_effort_label')),
    );
    expect(effortBounds.left - modelBounds.right, closeTo(4, 1));
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('codex_settings_effort_label')),
          )
          .style
          ?.fontWeight,
      FontWeight.w400,
    );

    await tester.tap(find.byKey(const ValueKey('codex_settings_advanced')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: modeButton,
        matching: find.byIcon(Icons.linear_scale_rounded),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('codex_settings_quick_panel')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('codex_settings_advanced_panel')),
      findsOneWidget,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('codex_effort_advanced')),
    );
    await tester.tap(find.byKey(const ValueKey('codex_effort_advanced')));
    await tester.pumpAndSettle();

    final ultraOption = find.byKey(
      const ValueKey('codex_effort_ultra_option'),
      skipOffstage: false,
    );
    expect(
      find.byKey(
        const ValueKey('codex_effort_max_option'),
        skipOffstage: false,
      ),
      findsOneWidget,
    );
    expect(ultraOption, findsOneWidget);
    await tester.ensureVisible(ultraOption);
    await tester.pumpAndSettle();
    await tester.tap(ultraOption);
    await tester.pumpAndSettle();

    expect(cubit.state.codexModelReasoningEffort, ReasoningEffort.ultra);
    expect(
      _decode(bridge.sentMessages.last),
      containsPair('modelReasoningEffort', 'ultra'),
    );

    await tester.tap(find.byKey(const ValueKey('codex_settings_advanced')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('codex_settings_quick_panel')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('codex_settings_effort_label')),
          )
          .data,
      'Ultra',
    );
    expect(
      find.byKey(const ValueKey('codex_settings_advanced_panel')),
      findsNothing,
    );
  });

  testWidgets('codex speed toggles Fast for the next turn', (tester) async {
    bridge.availableCodexModels = const ['gpt-5.6-sol'];
    bridge.availableCodexReasoningEfforts = const {
      'gpt-5.6-sol': ['low', 'medium', 'high', 'xhigh', 'ultra'],
    };
    bridge.availableCodexServiceTiers = const {
      'gpt-5.6-sol': ['priority'],
    };

    await tester.pumpWidget(_wrap(cubit));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('5.6 Sol High'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('codex_speed_button')));
    await tester.pumpAndSettle();

    expect(cubit.state.codexSpeed, CodexSpeed.standard);
    expect(_decode(bridge.sentMessages.last), {
      'type': 'set_codex_speed',
      'serviceTier': 'fast',
      'sessionId': 'codex-session',
    });
    bridge.emitMessage(
      const SystemMessage(
        subtype: 'set_codex_speed',
        provider: 'codex',
        serviceTier: 'fast',
      ),
      sessionId: 'codex-session',
    );
    await tester.pumpAndSettle();
    expect(cubit.state.codexSpeed, CodexSpeed.fast);
  });

  testWidgets('codex advanced Speed picker includes Fast', (tester) async {
    bridge.availableCodexModels = const ['gpt-5.6-sol'];
    bridge.availableCodexReasoningEfforts = const {
      'gpt-5.6-sol': ['low', 'medium', 'high', 'xhigh'],
    };
    bridge.availableCodexServiceTiers = const {
      'gpt-5.6-sol': ['priority'],
    };

    await tester.pumpWidget(_wrap(cubit));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('5.6 Sol High'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('codex_settings_advanced')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('codex_speed_advanced')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('codex_speed_fast_option')),
      findsOneWidget,
    );
  });

  testWidgets('open settings refresh on catalog-only and connection updates', (
    tester,
  ) async {
    bridge.availableCodexModels = const ['gpt-6.1-sol'];
    bridge.availableCodexReasoningEfforts = const {
      'gpt-6.1-sol': ['high'],
    };
    const metadata = {
      'gpt-6.1-sol': [CodexSpeed.fast, CodexSpeed('ultrafast', 'Ultrafast')],
    };
    bridge.availableCodexServiceTierMetadata = metadata;
    bridge.supportsExtendedTiers = true;
    const sessionSnapshot = SessionListMessage(
      sessions: [
        SessionInfo(
          id: 'codex-session',
          provider: 'codex',
          projectPath: '/workspace/app',
          status: 'idle',
          createdAt: '2026-10-31T00:00:00Z',
          lastActivityAt: '2026-10-31T00:00:00Z',
          codexModel: 'gpt-6.1-sol',
          codexModelReasoningEffort: 'high',
        ),
      ],
    );
    bridge.emitMessage(sessionSnapshot);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpWidget(_wrap(cubit));
    await tester.pumpAndSettle();
    await tester.tap(find.text('6.1 Sol High'));
    await tester.pumpAndSettle();
    expect(find.byType(PopupMenuButton<CodexSpeed>), findsOneWidget);
    final confirmedState = cubit.state;
    var stateChanges = 0;
    final stateSubscription = cubit.stream.listen((_) => stateChanges++);
    addTearDown(stateSubscription.cancel);

    bridge.availableCodexServiceTierMetadata = const {
      'gpt-6.1-sol': [CodexSpeed.fast],
    };
    bridge.emitMessage(sessionSnapshot);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(find.byType(PopupMenuButton<CodexSpeed>), findsNothing);

    bridge.availableCodexServiceTierMetadata = metadata;
    bridge.emitMessage(sessionSnapshot);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(find.byType(PopupMenuButton<CodexSpeed>), findsOneWidget);
    bridge.supportsExtendedTiers = false;
    bridge.notifyConnectionChanged();
    await tester.pumpAndSettle();
    expect(find.byType(PopupMenuButton<CodexSpeed>), findsNothing);
    expect(cubit.state, confirmedState);
    expect(stateChanges, 0);
  });

  testWidgets('codex model change prefers the first non-None Effort', (
    tester,
  ) async {
    bridge.availableCodexModels = const ['gpt-5.6-sol', 'gpt-5.4-mini'];
    bridge.availableCodexReasoningEfforts = const {
      'gpt-5.6-sol': ['xhigh', 'ultra'],
      'gpt-5.4-mini': ['low', 'medium'],
    };

    await tester.pumpWidget(_wrap(cubit));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('5.6 Sol Extra High'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('codex_settings_advanced')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('codex_model_advanced')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5.4 Mini').last);
    // The bridge/cubit are created in setUp's real async zone. Flush the
    // acknowledgement before advancing the modal's widget frames.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(
      _decode(bridge.sentMessages.last),
      containsPair('model', 'gpt-5.4-mini'),
    );
    expect(cubit.state.codexModel, 'gpt-5.4-mini');
    expect(
      tester
          .widget<CodexSettingsSheet>(find.byType(CodexSettingsSheet))
          .initialModel,
      'gpt-5.4-mini',
    );
    expect(
      _decode(bridge.sentMessages.last),
      containsPair('modelReasoningEffort', 'low'),
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('codex_settings_effort_label')),
          )
          .data,
      'Light',
    );
  });

  testWidgets('GPT-6 Astra excludes None and migrates it to Light', (
    tester,
  ) async {
    bridge.availableCodexModels = const ['gpt-5.6-sol', 'gpt-6-astra'];
    bridge.availableCodexReasoningEfforts = const {
      'gpt-5.6-sol': ['low', 'medium', 'high', 'xhigh', 'max', 'ultra'],
      'gpt-6-astra': [
        'none',
        'minimal',
        'low',
        'medium',
        'high',
        'xhigh',
        'max',
        'ultra',
      ],
    };
    cubit.setCodexModel('gpt-5.6-sol', reasoningEffort: ReasoningEffort.none);
    bridge.sentMessages.clear();

    await tester.pumpWidget(_wrap(cubit));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('5.6 Sol None'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('codex_settings_advanced')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('codex_model_advanced')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('6 Astra').last);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(cubit.state.codexModelReasoningEffort, ReasoningEffort.low);
    expect(
      _decode(bridge.sentMessages.last),
      containsPair('model', 'gpt-6-astra'),
    );
    expect(
      _decode(bridge.sentMessages.last),
      containsPair('modelReasoningEffort', 'low'),
    );

    await tester.tap(find.byKey(const ValueKey('codex_effort_advanced')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('codex_effort_none_option')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('codex_effort_minimal_option')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('codex_effort_low_option')),
      findsOneWidget,
    );
  });

  testWidgets('shows bar-level glow when running in plan mode', (tester) async {
    bridge.emitMessage(
      const SystemMessage(
        subtype: 'set_permission_mode',
        provider: 'codex',
        permissionMode: 'plan',
        executionMode: 'default',
        planMode: true,
      ),
      sessionId: 'codex-session',
    );
    bridge.emitMessage(
      const StatusMessage(status: ProcessStatus.running),
      sessionId: 'codex-session',
    );
    await tester.pumpWidget(_wrap(cubit));
    await tester.pump(const Duration(milliseconds: 100));

    expect(_stateIcon('Plan On'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(SessionModeBar),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is CustomPaint &&
              widget.painter.runtimeType.toString() == '_RotatingBorderPainter',
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('plan toggle updates in place for idle codex session', (
    tester,
  ) async {
    bridge.emitMessage(
      const StatusMessage(status: ProcessStatus.idle),
      sessionId: 'codex-session',
    );
    await tester.pumpWidget(_wrap(cubit));
    await tester.pump(const Duration(milliseconds: 100));

    await _openSettings(tester);
    final planSwitch = find.byKey(
      const ValueKey('session_settings_plan_switch'),
    );
    await tester.ensureVisible(planSwitch);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(planSwitch).value, isFalse);
    await tester.tap(planSwitch);
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Enable Plan Mode'), findsNothing);
    expect(bridge.sentMessages, isNotEmpty);
    final message = _decode(bridge.sentMessages.last);
    expect(message['type'], 'set_permission_mode');
    expect(message['planMode'], true);
    expect(message['executionMode'], 'default');
    // Both the open sheet and the bar follow.
    expect(tester.widget<SwitchListTile>(planSwitch).value, isTrue);
    expect(_stateIcon('Plan On'), findsOneWidget);
  });

  testWidgets('codex permissions change shows restart confirmation', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(cubit));
    await tester.pump(const Duration(milliseconds: 100));

    await _openSettingsRow(tester, 'session_settings_permissions_row');
    await tester.tap(find.text('Full access'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Change Approval Policy'), findsOneWidget);
    expect(find.textContaining('will restart the session'), findsOneWidget);
  });

  group('permission picker by platform', () {
    const palette = ValueKey('desktop_palette');

    Future<void> openCodexPicker(WidgetTester tester) async {
      await tester.pumpWidget(_wrap(cubit));
      await tester.pump(const Duration(milliseconds: 100));
      await _openSettingsRow(tester, 'session_settings_permissions_row');
    }

    testWidgets('desktop: a number key picks and Enter confirms the restart', (
      tester,
    ) async {
      await openCodexPicker(tester);
      expect(find.byKey(palette), findsOneWidget);
      // Only the settings sheet the picker was opened from.
      expect(find.byType(BottomSheet), findsOneWidget);
      bridge.sentMessages.clear();

      await tester.sendKeyEvent(LogicalKeyboardKey.digit2);
      await tester.pumpAndSettle();
      expect(find.byKey(palette), findsNothing);
      expect(find.text('Change Approval Policy'), findsOneWidget);
      expect(bridge.sentMessages, isEmpty);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(cubit.state.codexPermissionsMode, CodexPermissionsMode.autoReview);
      expect(bridge.sentMessages, isNotEmpty);
    });

    testWidgets('desktop: a held Enter does not confirm the restart', (
      tester,
    ) async {
      await openCodexPicker(tester);
      bridge.sentMessages.clear();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Change Approval Policy'), findsOneWidget);

      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(bridge.sentMessages, isEmpty);

      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(bridge.sentMessages, isNotEmpty);
    });

    testWidgets('desktop: Enter does not confirm Full access', (tester) async {
      await openCodexPicker(tester);
      bridge.sentMessages.clear();

      await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
      await tester.pumpAndSettle();
      expect(find.text('Change Approval Policy'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(bridge.sentMessages, isEmpty);
    });

    testWidgets('desktop: picking the current mode just closes', (
      tester,
    ) async {
      await openCodexPicker(tester);
      bridge.sentMessages.clear();

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(find.byKey(palette), findsNothing);
      expect(find.byType(AlertDialog), findsNothing);
      expect(bridge.sentMessages, isEmpty);
    });

    testWidgets('phone: Codex permissions stay in a bottom sheet', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        await openCodexPicker(tester);
        // The settings sheet and, over it, the picker.
        expect(find.byType(BottomSheet), findsNWidgets(2));
        expect(find.byKey(palette), findsNothing);

        await tester.tap(
          find.byKey(const ValueKey('codex_permissions_option_autoReview')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsOneWidget);
        expect(find.text('Change Approval Policy'), findsOneWidget);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('phone: Claude permission modes stay in a bottom sheet', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final claudeCubit = ChatSessionCubit(
        sessionId: 'claude-phone-session',
        provider: Provider.claude,
        bridge: bridge,
        streamingCubit: streamingCubit,
      );
      try {
        await tester.pumpWidget(_wrap(claudeCubit));
        await tester.pump(const Duration(milliseconds: 100));
        await _openSettingsRow(tester, 'session_settings_permission_row');
        expect(find.byType(BottomSheet), findsNWidgets(2));
        expect(find.byKey(palette), findsNothing);

        await tester.tap(
          find.byKey(const ValueKey('permission_mode_option_plan')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsOneWidget);
        expect(find.byType(AlertDialog), findsOneWidget);
      } finally {
        debugDefaultTargetPlatformOverride = null;
        await claudeCubit.close();
        await tester.pump(const Duration(seconds: 1));
      }
    });
  });

  testWidgets('codex mode bar does not render separate sandbox control', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(cubit));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Sandbox'), findsNothing);
    expect(find.byType(SandboxModeChip), findsNothing);
    expect(_stateIcon('Permissions: Default'), findsOneWidget);
  });

  group('one button for the whole bar', () {
    ChatSessionCubit claude(String sessionId) {
      bridge.claudeSessionSettings = true;
      final claudeCubit = ChatSessionCubit(
        sessionId: sessionId,
        provider: Provider.claude,
        bridge: bridge,
        streamingCubit: streamingCubit,
      );
      addTearDown(claudeCubit.close);
      return claudeCubit;
    }

    for (final (brightness, claudeColor, codexColor) in [
      (Brightness.dark, null, codexAccentDark),
      (Brightness.light, claudeAccentLight, codexAccentLight),
    ]) {
      testWidgets('model and mark take the tool colour (${brightness.name})', (
        tester,
      ) async {
        final theme = brightness == Brightness.dark
            ? AppTheme.darkTheme
            : AppTheme.lightTheme;

        Future<void> expectColour(
          ChatSessionCubit barCubit,
          Type chip,
          Color expected,
        ) async {
          await tester.pumpWidget(_wrap(barCubit, theme: theme));
          await tester.pump(const Duration(milliseconds: 100));
          final mark = tester.widget<ProviderIcon>(
            find.descendant(
              of: find.byType(chip),
              matching: find.byType(ProviderIcon),
            ),
          );
          final label = tester.widget<Text>(
            find.descendant(of: find.byType(chip), matching: find.byType(Text)),
          );
          expect(mark.color, expected);
          expect(label.style?.color, expected);
        }

        await expectColour(cubit, CodexModelChip, codexColor);
        await expectColour(
          claude('claude-colour-${brightness.name}'),
          ClaudeModelChip,
          claudeColor ?? theme.colorScheme.primary,
        );
      });
    }

    testWidgets('tapping a state icon opens the settings sheet, not a picker', (
      tester,
    ) async {
      final claudeCubit = claude('claude-whole-bar');
      await tester.pumpWidget(_wrap(claudeCubit));
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(find.byType(SandboxModeChip));
      await tester.pumpAndSettle();

      expect(find.byType(ClaudeSettingsSheet), findsOneWidget);
      expect(
        find.byKey(const ValueKey('session_run_settings')),
        findsOneWidget,
      );
      expect(find.text('Sandbox (Safe Mode)'), findsNothing);
    });

    testWidgets('claude sandbox changes from the sheet after confirmation', (
      tester,
    ) async {
      final claudeCubit = claude('claude-sheet-sandbox');
      var savedDraft = false;
      await tester.pumpWidget(
        _wrap(claudeCubit, onBeforeRestart: () async => savedDraft = true),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(_stateIcon('Sandbox: Standard'), findsOneWidget);

      await _openSettingsRow(tester, 'session_settings_sandbox_row');
      await tester.tap(find.text('Sandbox (Safe Mode)'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(claudeCubit.state.sandboxMode, SandboxMode.off);

      await tester.tap(find.text('Restart'));
      await tester.pumpAndSettle();

      expect(savedDraft, isTrue);
      expect(claudeCubit.state.sandboxMode, SandboxMode.on);
      expect(_stateIcon('Sandbox: On'), findsOneWidget);
      // The settings sheet stayed open and shows the new value.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('session_settings_sandbox_row')),
          matching: find.text('Sandbox (Safe Mode)'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('claude permission changes from the sheet', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        final claudeCubit = claude('claude-sheet-permission');
        await tester.pumpWidget(_wrap(claudeCubit));
        await tester.pump(const Duration(milliseconds: 100));

        await _openSettingsRow(tester, 'session_settings_permission_row');
        await tester.tap(
          find.byKey(const ValueKey('permission_mode_option_acceptEdits')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Restart'));
        await tester.pumpAndSettle();

        expect(claudeCubit.state.permissionMode, PermissionMode.acceptEdits);
        expect(_stateIcon('Permission: Edits'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('session_settings_permission_row')),
            matching: find.text(PermissionMode.acceptEdits.label),
          ),
          findsOneWidget,
        );
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('the codex sheet holds plan mode and permissions', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(cubit));
      await tester.pump(const Duration(milliseconds: 100));

      await _openSettings(tester);

      expect(find.byType(CodexSettingsSheet), findsOneWidget);
      expect(
        find.byKey(const ValueKey('session_settings_plan_switch')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('session_settings_permissions_row')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('session_settings_sandbox_row')),
        findsNothing,
      );
    });
  });
}
