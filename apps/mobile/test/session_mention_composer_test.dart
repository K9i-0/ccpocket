import 'package:ccpocket/features/chat_session/state/chat_session_cubit.dart';
import 'package:ccpocket/features/chat_session/state/streaming_state_cubit.dart';
import 'package:ccpocket/features/chat_session/widgets/chat_input_with_overlays.dart';
import 'package:ccpocket/features/settings/state/settings_cubit.dart';
import 'package:ccpocket/l10n/app_localizations.dart';
import 'package:ccpocket/l10n/app_localizations_delegates.dart';
import 'package:ccpocket/models/messages.dart';
import 'package:ccpocket/providers/bridge_cubits.dart';
import 'package:ccpocket/services/bridge_service.dart';
import 'package:ccpocket/services/database_service.dart';
import 'package:ccpocket/services/draft_service.dart';
import 'package:ccpocket/services/prompt_history_service.dart';
import 'package:ccpocket/utils/composer_tokens.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'chat_screen/helpers/chat_test_helpers.dart' show MockBridgeService;

class _Bridge extends MockBridgeService {
  _Bridge({required this.messaging});
  final bool messaging;

  @override
  bool get supportsSessionMessaging => messaging;
}

SessionInfo _session(String id, {String? name, String provider = 'claude'}) {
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const nativePasteChannel = MethodChannel('ccpocket/native_paste_bridge');

  Future<ComposerTextEditingController> pumpComposer(
    WidgetTester tester, {
    required bool messaging,
    List<SessionInfo>? sessions,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(nativePasteChannel, (_) async => null);
    final bridge = _Bridge(messaging: messaging);
    final streaming = StreamingStateCubit();
    final chat = ChatSessionCubit(
      sessionId: 'me',
      bridge: bridge,
      streamingCubit: streaming,
    );
    final input = ComposerTextEditingController();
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
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: MultiRepositoryProvider(
          providers: [
            RepositoryProvider<BridgeService>.value(value: bridge),
            RepositoryProvider<DraftService>.value(value: DraftService(prefs)),
            RepositoryProvider<PromptHistoryService>.value(
              value: PromptHistoryService(DatabaseService()),
            ),
          ],
          child: MultiBlocProvider(
            providers: [
              BlocProvider<SettingsCubit>(create: (_) => SettingsCubit(prefs)),
              BlocProvider<FileListCubit>(
                create: (_) => FileListCubit(const [], bridge.fileList),
              ),
              BlocProvider<ActiveSessionsCubit>(
                create: (_) => ActiveSessionsCubit(
                  sessions ??
                      [
                        _session('me'),
                        _session('aa11', name: 'Render', provider: 'codex'),
                      ],
                  const Stream.empty(),
                ),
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
    return input;
  }

  testWidgets('offers the other sessions after @ and inserts the name', (
    tester,
  ) async {
    final input = await pumpComposer(tester, messaging: true);
    await tester.enterText(find.byKey(const ValueKey('message_input')), '@');
    await tester.pump();

    expect(find.text('@Render'), findsOneWidget);
    expect(find.text('Codex'), findsOneWidget);

    await tester.tap(find.text('@Render'));
    await tester.pump();
    expect(input.text, '@Render ');
  });

  testWidgets(
    'highlights multi-word session mention after selection in composer',
    (tester) async {
      final input = await pumpComposer(
        tester,
        messaging: true,
        sessions: [
          _session('me'),
          _session('aa11', name: 'App Release Process', provider: 'codex'),
        ],
      );
      await tester.enterText(
        find.byKey(const ValueKey('message_input')),
        '@App',
      );
      await tester.pump();

      expect(find.text('@App Release Process'), findsOneWidget);
      await tester.tap(find.text('@App Release Process'));
      await tester.pump();
      expect(input.text, '@App Release Process ');

      final context = tester.element(
        find.byKey(const ValueKey('message_input')),
      );
      final palette = ComposerTokenPalette.fromTheme(Theme.of(context));
      final span = input.buildTextSpan(
        context: context,
        style: const TextStyle(fontSize: 14),
        withComposing: false,
      );
      final children = span.children!.whereType<TextSpan>().toList();
      expect(
        children.any(
          (child) =>
              child.text == '@App Release Process' &&
              child.style?.backgroundColor == palette.sessionBackground &&
              child.style?.color == palette.sessionForeground,
        ),
        isTrue,
      );
    },
  );

  testWidgets('offers no sessions when the Bridge has no session messaging', (
    tester,
  ) async {
    await pumpComposer(tester, messaging: false);
    await tester.enterText(find.byKey(const ValueKey('message_input')), '@');
    await tester.pump();

    expect(find.text('@Render'), findsNothing);
  });
}
