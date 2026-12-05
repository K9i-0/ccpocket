import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:ccpocket/features/session_list/widgets/machine_edit_sheet.dart';
import 'package:ccpocket/features/session_list/state/session_list_cubit.dart';
import 'package:ccpocket/features/codex_session/codex_session_screen.dart';
import 'package:ccpocket/features/chat_session/state/chat_session_cubit.dart';
import 'package:ccpocket/features/chat_session/widgets/chat_message_list.dart';
import 'package:ccpocket/features/session_list/session_list_screen.dart';
import 'package:ccpocket/features/session_list/widgets/connect_form.dart';
import 'package:ccpocket/features/session_list/widgets/home_content.dart';
import 'package:ccpocket/features/session_list/workspace_shell_screen.dart';
import 'package:ccpocket/features/settings/state/settings_cubit.dart';
import 'package:ccpocket/features/workspace/workspace_layout_metrics.dart';
import 'package:ccpocket/l10n/app_localizations.dart';
import 'package:ccpocket/l10n/app_localizations_delegates.dart';
import 'package:ccpocket/models/machine.dart';
import 'package:ccpocket/router/app_router.dart';
import 'package:ccpocket/router/session_stack_navigation.dart';
import 'package:ccpocket/router/session_route_observer.dart';
import 'package:ccpocket/models/messages.dart';
import 'package:ccpocket/providers/bridge_cubits.dart';
import 'package:ccpocket/providers/machine_manager_cubit.dart';
import 'package:ccpocket/providers/unseen_sessions_cubit.dart';
import 'package:ccpocket/services/app_icon_service.dart';
import 'package:ccpocket/services/bridge_service.dart';
import 'package:ccpocket/services/connect_deep_link_scope.dart';
import 'package:ccpocket/services/connection_url_parser.dart';
import 'package:ccpocket/services/draft_service.dart';
import 'package:ccpocket/services/in_app_review_service.dart';
import 'package:ccpocket/services/machine_manager_service.dart';
import 'package:ccpocket/services/notification_service.dart';
import 'package:ccpocket/services/revenuecat_service.dart';
import 'package:ccpocket/services/ssh_startup_service.dart';
import 'package:ccpocket/services/support_banner_service.dart';
import 'package:ccpocket/theme/app_theme.dart';
import 'package:ccpocket/widgets/session_card.dart';
import 'package:ccpocket/widgets/chat_input_bar.dart';
import 'package:ccpocket/features/git/git_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/bridge_version_test_values.dart';

class _MockBridgeService extends BridgeService {
  final _connectionController =
      StreamController<BridgeConnectionState>.broadcast();
  final _messageController = StreamController<ServerMessage>.broadcast();
  final _activeSessionsController =
      StreamController<List<SessionInfo>>.broadcast();
  final _stoppedSessionsController = StreamController<String>.broadcast();
  final _recentSessionsController =
      StreamController<List<RecentSession>>.broadcast();
  final _galleryController = StreamController<List<GalleryImage>>.broadcast();
  final _projectHistoryController = StreamController<List<String>>.broadcast();
  final _fileListController = StreamController<List<String>>.broadcast();

  BridgeConnectionState _state;
  List<SessionInfo> _sessions = const [];
  List<GalleryImage> _images = const [];
  final String? _lastUrl;
  final sentMessages = <ClientMessage>[];
  bool disconnectCalled = false;
  int sessionListRequests = 0;

  _MockBridgeService({
    BridgeConnectionState initialState = BridgeConnectionState.connected,
    this._lastUrl,
  }) : _state = initialState;

  @override
  Stream<BridgeConnectionState> get connectionStatus =>
      _connectionController.stream;

  @override
  Stream<ServerMessage> get messages => _messageController.stream;

  @override
  Stream<ServerMessage> messagesForSession(String sessionId) => messages;

  @override
  Stream<List<SessionInfo>> get sessionList => _activeSessionsController.stream;

  @override
  Stream<String> get stoppedSessions => _stoppedSessionsController.stream;

  @override
  Stream<List<RecentSession>> get recentSessionsStream =>
      _recentSessionsController.stream;

  @override
  Stream<List<GalleryImage>> get galleryStream => _galleryController.stream;

  @override
  Stream<List<String>> get projectHistoryStream =>
      _projectHistoryController.stream;

  @override
  Stream<List<String>> get fileList => _fileListController.stream;

  @override
  bool get isConnected => _state == BridgeConnectionState.connected;

  @override
  String? get lastUrl => _lastUrl;

  @override
  List<SessionInfo> get sessions => _sessions;

  @override
  String? get httpBaseUrl => 'http://localhost:8765';

  @override
  bool get recentSessionsHasMore => false;

  @override
  String? get currentProjectFilter => null;

  @override
  List<GalleryImage> get galleryImages => _images;

  void emitConnection(BridgeConnectionState state) {
    _state = state;
    _connectionController.add(state);
  }

  void emitSessions(List<SessionInfo> sessions) {
    _sessions = sessions;
    _activeSessionsController.add(sessions);
  }

  void emitStopped(String sessionId) {
    _stoppedSessionsController.add(sessionId);
  }

  void emitRecentSessions(List<RecentSession> sessions) {
    _recentSessionsController.add(sessions);
  }

  void emitMessage(ServerMessage message) {
    _messageController.add(message);
  }

  void setGalleryImages(List<GalleryImage> images) {
    _images = images;
    _galleryController.add(images);
  }

  @override
  void requestSessionList() {
    sessionListRequests++;
  }

  @override
  void requestProjectHistory() {}

  @override
  void requestRecentSessions({int? limit, int? offset, String? projectPath}) {}

  @override
  void switchFilter({
    String? projectPath,
    String? provider,
    bool? namedOnly,
    String? searchQuery,
    int pageSize = 20,
    RecentSessionsExtraFilters extraFilters = RecentSessionsExtraFilters.none,
  }) {}

  @override
  void loadMoreRecentSessions({
    int pageSize = 20,
    String? projectPath,
    int? offset,
    String requestScope = 'list',
  }) {}

  @override
  void requestGallery({String? projectPath, String? sessionId}) {
    _galleryController.add(_images);
  }

  final List<String> stoppedSessionIds = [];

  @override
  void stopSession(String sessionId) {
    stoppedSessionIds.add(sessionId);
    emitStopped(sessionId);
  }

  @override
  void requestSessionHistory(String sessionId) {}

  @override
  void requestFileList(String projectPath) {}

  @override
  void interrupt(String sessionId, {bool retract = false}) {}

  @override
  void send(ClientMessage message) {
    sentMessages.add(message);
  }

  @override
  void disconnect() {
    disconnectCalled = true;
    emitConnection(BridgeConnectionState.disconnected);
  }

  @override
  void dispose() {
    _connectionController.close();
    _messageController.close();
    _activeSessionsController.close();
    _stoppedSessionsController.close();
    _recentSessionsController.close();
    _galleryController.close();
    _projectHistoryController.close();
    _fileListController.close();
  }
}

class _FakeRevenueCatService extends RevenueCatService {
  _FakeRevenueCatService()
    : super(publicApiKey: '', platform: TargetPlatform.macOS) {
    supporterState.value = const SupporterState.inactive();
    catalogState.value = const SupportCatalogState.unavailable();
  }
}

class _SeededSettingsCubit extends SettingsCubit {
  _SeededSettingsCubit(super.prefs, {required String? activeMachineId}) {
    emit(state.copyWith(activeMachineId: activeMachineId));
  }
}

class _FakeSshStartupService extends SshStartupService {
  final Completer<SshResult> updateCompleter = Completer<SshResult>();

  _FakeSshStartupService(super.machineManager);

  @override
  Future<SshResult> updateBridgeServer(
    String machineId, {
    String? password,
    Future<String?> Function()? promptForPassword,
  }) {
    return updateCompleter.future;
  }
}

class _StaticMachineManagerService implements MachineManagerService {
  final _controller = StreamController<List<MachineWithStatus>>.broadcast();
  List<MachineWithStatus> statuses;
  final String? sshPassword;
  final markedConnected = <String>[];

  _StaticMachineManagerService({this.statuses = const [], this.sshPassword});

  @override
  Stream<List<MachineWithStatus>> get machines => _controller.stream;

  @override
  List<Machine> get currentMachines =>
      statuses.map((status) => status.machine).toList();

  @override
  List<MachineWithStatus> get machinesWithStatus => statuses;

  @override
  Future<void> init() async {
    _controller.add(statuses);
  }

  @override
  Future<void> checkAllHealth() async {
    _controller.add(statuses);
  }

  @override
  Future<MachineStatus> checkHealth(
    String machineId, {
    Duration timeout = const Duration(seconds: 5),
    String? password,
    Future<String?> Function()? promptForPassword,
  }) async {
    for (final status in statuses) {
      if (status.machine.id == machineId) return status.status;
    }
    return MachineStatus.unknown;
  }

  @override
  Future<Machine> recordConnection({
    required String host,
    required int port,
    String? apiKey,
    String? name,
    bool? useSsl,
    BridgeConnectionMode? connectionMode,
    bool markFavorite = false,
  }) async => Machine(
    id: 'recorded',
    host: host,
    port: port,
    name: name,
    useSsl: useSsl ?? false,
    connectionMode: connectionMode ?? BridgeConnectionMode.automatic,
  );

  @override
  Future<void> addMachine(
    Machine machine, {
    String? apiKey,
    String? sshPassword,
    String? sshPrivateKey,
    String? sshJumpPassword,
    String? sshJumpPrivateKey,
  }) async {}

  @override
  Future<void> updateMachine(
    Machine machine, {
    String? apiKey,
    String? sshPassword,
    String? sshPrivateKey,
    String? sshJumpPassword,
    String? sshJumpPrivateKey,
    bool clearApiKey = false,
    bool clearCredentials = false,
    bool clearJumpCredentials = false,
  }) async {}

  @override
  Future<void> deleteMachine(String id) async {}

  @override
  Future<void> toggleFavorite(String machineId) async {}

  @override
  Machine? getMachine(String id) {
    for (final status in statuses) {
      if (status.machine.id == id) return status.machine;
    }
    return null;
  }

  @override
  Future<String?> getApiKey(String machineId) async => null;

  @override
  Future<String?> getSshPassword(String machineId) async => sshPassword;

  @override
  Future<String?> getSshPrivateKey(String machineId) async => null;

  @override
  Future<String?> getSshJumpPassword(String machineId) async => null;

  @override
  Future<String?> getSshJumpPrivateKey(String machineId) async => null;

  @override
  Future<String> buildWsUrl(String machineId) async => 'ws://127.0.0.1:8765';

  @override
  Future<String> buildWsUrlWithSshCredentials(
    String machineId, {
    String? password,
    Future<String?> Function()? promptForPassword,
  }) async => 'ws://127.0.0.1:8765';

  @override
  void configureBridgeTunnelResolvers({
    BridgeWsUrlResolver? wsUrlResolver,
    BridgeHttpBaseUrlResolver? httpBaseUrlResolver,
    BridgeTunnelMachineIdResolver? machineIdForLocalPort,
  }) {}

  @override
  Machine createNew({
    String? name,
    required String host,
    int port = 8765,
    bool useSsl = false,
  }) => Machine(id: 'new', host: host, port: port, name: name, useSsl: useSsl);

  @override
  void markConnected(String host, int port) {
    markedConnected.add('$host:$port');
  }

  @override
  Machine? findByBridgeEndpoint(String host, int port) =>
      findByHostPort(host, port);

  @override
  Machine? findByHostPort(String host, int port) {
    for (final status in statuses) {
      final machine = status.machine;
      if (machine.host == host && machine.port == port) return machine;
    }
    return null;
  }

  @override
  void startPeriodicHealthCheck({Duration? interval}) {}

  @override
  void stopPeriodicHealthCheck() {}

  @override
  void dispose() {
    _controller.close();
  }

  void replaceStatuses(List<MachineWithStatus> nextStatuses) {
    statuses = nextStatuses;
    _controller.add(statuses);
  }
}

Widget _buildWorkspaceApp({
  required _MockBridgeService bridge,
  required SettingsCubit settingsCubit,
  required DraftService draftService,
  required RevenueCatService revenueCatService,
  required SupportBannerService supportBannerService,
  List<RecentSession>? debugRecentSessions,
  GlobalKey<WorkspaceShellScreenState>? shellKey,
  TargetPlatform platform = TargetPlatform.macOS,
  Locale locale = const Locale('en'),
  bool sessionListOnly = false,
  bool adaptiveHome = false,
  AppRouter? router,
  MachineManagerCubit? machineManagerCubit,
  ValueChanged<WorkspaceSessionSelection>? onSelectWorkspaceSession,
  ValueNotifier<ConnectionParams?>? connectDeepLinkNotifier,
}) {
  final sessionListCubit = SessionListCubit(bridge: bridge);
  final connectionCubit = ConnectionCubit(
    bridge.isConnected
        ? BridgeConnectionState.connected
        : BridgeConnectionState.disconnected,
    bridge.connectionStatus,
  );
  final activeSessionsCubit = ActiveSessionsCubit(const [], bridge.sessionList);
  final galleryCubit = GalleryCubit(const [], bridge.galleryStream);
  final fileListCubit = FileListCubit(const [], bridge.fileList);
  final projectHistoryCubit = ProjectHistoryCubit(
    const [],
    bridge.projectHistoryStream,
  );
  final workspaceProjectsCubit = WorkspaceProjectsCubit(
    bridge.projectsState,
    bridge.projectsStream,
  );
  final resolvedMachineManagerCubit =
      machineManagerCubit ??
      MachineManagerCubit(_StaticMachineManagerService(), null);

  return MultiRepositoryProvider(
    providers: [
      RepositoryProvider<BridgeService>.value(value: bridge),
      RepositoryProvider<DraftService>.value(value: draftService),
      RepositoryProvider<RevenueCatService>.value(value: revenueCatService),
      RepositoryProvider<SupportBannerService>.value(
        value: supportBannerService,
      ),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider<ConnectionCubit>.value(value: connectionCubit),
        BlocProvider<ActiveSessionsCubit>.value(value: activeSessionsCubit),
        BlocProvider<GalleryCubit>.value(value: galleryCubit),
        BlocProvider<FileListCubit>.value(value: fileListCubit),
        BlocProvider<ProjectHistoryCubit>.value(value: projectHistoryCubit),
        BlocProvider<WorkspaceProjectsCubit>.value(
          value: workspaceProjectsCubit,
        ),
        BlocProvider<SessionListCubit>.value(value: sessionListCubit),
        BlocProvider<MachineManagerCubit>.value(
          value: resolvedMachineManagerCubit,
        ),
        BlocProvider<SettingsCubit>.value(value: settingsCubit),
      ],
      child: _wrapConnectDeepLinkScope(
        connectDeepLinkNotifier,
        router != null
            ? MaterialApp.router(
                routerConfig: router.config(
                  navigatorObservers: () => [SessionRouteObserver()],
                ),
                localizationsDelegates: appLocalizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                locale: locale,
                theme: AppTheme.darkTheme.copyWith(platform: platform),
              )
            : MaterialApp(
                localizationsDelegates: appLocalizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                locale: locale,
                theme: AppTheme.darkTheme.copyWith(platform: platform),
                home: Scaffold(
                  body: SizedBox(
                    width: 1400,
                    height: 900,
                    child: adaptiveHome
                        ? AdaptiveHomeScreen(
                            debugRecentSessions: debugRecentSessions,
                          )
                        : sessionListOnly
                        ? SessionListScreen(
                            debugRecentSessions: debugRecentSessions,
                            embedded: onSelectWorkspaceSession != null,
                            onSelectWorkspaceSession: onSelectWorkspaceSession,
                          )
                        : WorkspaceShellScreen(
                            key: shellKey,
                            debugRecentSessions: debugRecentSessions,
                          ),
                  ),
                ),
              ),
      ),
    ),
  );
}

Widget _wrapConnectDeepLinkScope(
  ValueNotifier<ConnectionParams?>? notifier,
  Widget child,
) {
  if (notifier == null) return child;
  return ConnectDeepLinkScope(notifier: notifier, child: child);
}

RecentSession _recentSession(String id) => RecentSession(
  sessionId: id,
  firstPrompt: 'Prompt $id',
  created: '2025-01-01T00:00:00Z',
  modified: '2025-01-01T00:00:00Z',
  gitBranch: 'main',
  projectPath: '/Users/demo/project-$id',
  isSidechain: false,
);

SessionInfo _runningSession({
  required String id,
  Provider provider = Provider.claude,
}) => SessionInfo(
  id: id,
  provider: provider.value,
  projectPath: '/Users/demo/project-$id',
  status: 'idle',
  createdAt: '2025-01-01T00:00:00Z',
  lastActivityAt: '2025-01-01T00:00:00Z',
  gitBranch: 'main',
  lastMessage: 'Waiting',
);

Future<SettingsCubit> _createSettingsCubit(_MockBridgeService bridge) async {
  final prefs = await SharedPreferences.getInstance();
  final revenueCatService = _FakeRevenueCatService();
  return SettingsCubit(
    prefs,
    bridgeService: bridge,
    revenueCatService: revenueCatService,
    appIconService: AppIconService(platform: TargetPlatform.macOS),
  );
}

Future<SupportBannerService> _createSupportBannerService() async {
  final prefs = await SharedPreferences.getInstance();
  return SupportBannerService(
    prefs: prefs,
    reviewService: InAppReviewService(prefs: prefs),
  );
}

Future<void> _pumpUi(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    NotificationService.instance.clearActiveSession();
  });

  testWidgets('shows a scoped localized Codex writer conflict', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final bridge = _MockBridgeService();
    final settingsCubit = await _createSettingsCubit(bridge);
    final draftService = DraftService(await SharedPreferences.getInstance());
    final revenueCatService = _FakeRevenueCatService();
    final supportBannerService = await _createSupportBannerService();

    await tester.pumpWidget(
      _buildWorkspaceApp(
        bridge: bridge,
        settingsCubit: settingsCubit,
        draftService: draftService,
        revenueCatService: revenueCatService,
        supportBannerService: supportBannerService,
        debugRecentSessions: [_recentSession('one')],
        locale: const Locale('ja'),
        sessionListOnly: true,
      ),
    );
    bridge.emitRecentSessions([_recentSession('one')]);
    await _pumpUi(tester);

    await tester.tap(find.byKey(const ValueKey('recent_session_one')));
    await _pumpUi(tester);
    final firstResumeRequestId =
        (jsonDecode(bridge.sentMessages.last.toJson())
                as Map<String, dynamic>)['resumeRequestId']
            as String;

    bridge.emitMessage(
      SystemMessage(
        subtype: 'session_resume_failed',
        sourceSessionId: 'other-session',
        resumeRequestId: firstResumeRequestId,
      ),
    );
    await tester.pump();

    bridge.emitMessage(
      ErrorMessage(
        message: 'writer conflict',
        errorCode: 'codex_thread_writer_conflict',
        sessionId: 'other-session',
        requestId: firstResumeRequestId,
      ),
    );
    await tester.pump();
    expect(
      find.text('Codex Desktop または Codex App を閉じてから、もう一度お試しください。'),
      findsNothing,
    );

    bridge.emitMessage(
      SystemMessage(
        subtype: 'session_resume_failed',
        sourceSessionId: 'one',
        resumeRequestId: firstResumeRequestId,
      ),
    );
    bridge.emitMessage(
      ErrorMessage(
        message: 'writer conflict',
        errorCode: 'codex_thread_writer_conflict',
        sessionId: 'one',
        requestId: firstResumeRequestId,
      ),
    );
    await tester.pump();

    expect(
      find.text('Codex Desktop または Codex App を閉じてから、もう一度お試しください。'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('app_toast')));
    await tester.pumpAndSettle();
    bridge.emitMessage(
      ErrorMessage(
        message: 'writer conflict',
        errorCode: 'codex_thread_writer_conflict',
        sessionId: 'one',
        requestId: firstResumeRequestId,
      ),
    );
    await tester.pump();
    expect(
      find.text('Codex Desktop または Codex App を閉じてから、もう一度お試しください。'),
      findsNothing,
    );

    await tester.tap(find.byKey(const ValueKey('recent_session_one')));
    await _pumpUi(tester);
    final secondResumeRequestId =
        (jsonDecode(bridge.sentMessages.last.toJson())
                as Map<String, dynamic>)['resumeRequestId']
            as String;
    expect(secondResumeRequestId, isNot(firstResumeRequestId));
    bridge.emitMessage(
      SystemMessage(
        subtype: 'session_resume_failed',
        sourceSessionId: 'one',
        resumeRequestId: secondResumeRequestId,
      ),
    );
    bridge.emitMessage(
      ErrorMessage(
        message: 'restore timed out',
        sessionId: 'one',
        requestId: secondResumeRequestId,
      ),
    );
    bridge.emitMessage(
      ErrorMessage(
        message: 'late writer conflict',
        errorCode: 'codex_thread_writer_conflict',
        sessionId: 'one',
        requestId: secondResumeRequestId,
      ),
    );
    await tester.pump();
    expect(
      find.text('Codex Desktop または Codex App を閉じてから、もう一度お試しください。'),
      findsNothing,
    );
  });

  testWidgets('rejected resume explains why the tap did nothing', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final bridge = _MockBridgeService();
    final settingsCubit = await _createSettingsCubit(bridge);
    final draftService = DraftService(await SharedPreferences.getInstance());
    final revenueCatService = _FakeRevenueCatService();
    final supportBannerService = await _createSupportBannerService();

    await tester.pumpWidget(
      _buildWorkspaceApp(
        bridge: bridge,
        settingsCubit: settingsCubit,
        draftService: draftService,
        revenueCatService: revenueCatService,
        supportBannerService: supportBannerService,
        debugRecentSessions: [_recentSession('one')],
        sessionListOnly: true,
      ),
    );
    bridge.emitRecentSessions([_recentSession('one')]);
    await _pumpUi(tester);

    Future<String> tapAndFail() async {
      final recentSession = find.byKey(const ValueKey('recent_session_one'));
      await tester.scrollUntilVisible(
        recentSession,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(recentSession);
      await _pumpUi(tester);
      final resumeRequestId =
          (jsonDecode(bridge.sentMessages.last.toJson())
                  as Map<String, dynamic>)['resumeRequestId']
              as String;
      bridge.emitMessage(
        SystemMessage(
          subtype: 'session_resume_failed',
          sourceSessionId: 'one',
          resumeRequestId: resumeRequestId,
        ),
      );
      return resumeRequestId;
    }

    const pathNotAllowed =
        '"D:\\Projects\\my-app" is outside the folders this Bridge allows. '
        'Add it to BRIDGE_ALLOWED_DIRS (comma-separated) and restart the '
        'Bridge.';

    // Bridge 1.106.0 and older: the error carries no sessionId/requestId.
    await tapAndFail();
    bridge.emitMessage(
      const ErrorMessage(
        message: 'Project path not allowed',
        errorCode: 'path_not_allowed',
        path: r'D:\Projects\my-app',
      ),
    );
    await tester.pump();
    expect(find.text(pathNotAllowed), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('app_toast')));
    await tester.pumpAndSettle();

    // An unrelated path error with no failed resume pending stays silent.
    bridge.emitMessage(
      const ErrorMessage(
        message: 'Project path not allowed',
        errorCode: 'path_not_allowed',
        path: r'D:\Projects\my-app',
      ),
    );
    await tester.pump();
    expect(find.text(pathNotAllowed), findsNothing);

    // Newer Bridges correlate the error with the resume request.
    final correlatedRequestId = await tapAndFail();
    bridge.emitMessage(
      ErrorMessage(
        message: 'Project path not allowed',
        errorCode: 'path_not_allowed',
        path: r'D:\Projects\my-app',
        sessionId: 'one',
        requestId: correlatedRequestId,
      ),
    );
    await tester.pump();
    expect(find.text(pathNotAllowed), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('app_toast')));
    await tester.pumpAndSettle();

    // Other resume failures show the Bridge's own message.
    final otherRequestId = await tapAndFail();
    bridge.emitMessage(
      ErrorMessage(
        message: 'Project not found: p1',
        errorCode: 'project_not_found',
        sessionId: 'one',
        requestId: otherRequestId,
      ),
    );
    await tester.pump();
    expect(find.text('Project not found: p1'), findsOneWidget);
  });

  testWidgets(
    'matching resume creation selects session and clears correlation',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final bridge = _MockBridgeService();
      final settingsCubit = await _createSettingsCubit(bridge);
      final draftService = DraftService(await SharedPreferences.getInstance());
      final revenueCatService = _FakeRevenueCatService();
      final supportBannerService = await _createSupportBannerService();
      WorkspaceSessionSelection? selectedSession;

      await tester.pumpWidget(
        _buildWorkspaceApp(
          bridge: bridge,
          settingsCubit: settingsCubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
          debugRecentSessions: [_recentSession('one')],
          sessionListOnly: true,
          onSelectWorkspaceSession: (selection) => selectedSession = selection,
        ),
      );
      bridge.emitRecentSessions([_recentSession('one')]);
      await _pumpUi(tester);

      final recentSession = find.byKey(const ValueKey('recent_session_one'));
      await tester.scrollUntilVisible(
        recentSession,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(recentSession);
      await _pumpUi(tester);
      final resumeRequestId =
          (jsonDecode(bridge.sentMessages.last.toJson())
                  as Map<String, dynamic>)['resumeRequestId']
              as String;

      bridge.emitMessage(
        SystemMessage(
          subtype: 'session_created',
          sessionId: 'resumed-one',
          resumeRequestId: resumeRequestId,
          provider: 'codex',
          projectPath: '/Users/demo/project-one',
        ),
      );
      await _pumpUi(tester);

      expect(selectedSession?.sessionId, 'resumed-one');

      bridge.emitMessage(
        SystemMessage(
          subtype: 'session_resume_failed',
          sourceSessionId: 'one',
          resumeRequestId: resumeRequestId,
        ),
      );
      bridge.emitMessage(
        ErrorMessage(
          message: 'late writer conflict',
          errorCode: 'codex_thread_writer_conflict',
          sessionId: 'one',
          requestId: resumeRequestId,
        ),
      );
      await tester.pump();
      expect(
        find.text('Close Codex Desktop or the Codex App, then try again.'),
        findsNothing,
      );
    },
  );

  testWidgets(
    'file browser spans center and right, restores back and closes on session change',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final bridge = _MockBridgeService();
      final settingsCubit = await _createSettingsCubit(bridge);
      final draftService = DraftService(await SharedPreferences.getInstance());
      final revenueCatService = _FakeRevenueCatService();
      final supportBannerService = await _createSupportBannerService();
      final shellKey = GlobalKey<WorkspaceShellScreenState>();
      await tester.pumpWidget(
        _buildWorkspaceApp(
          bridge: bridge,
          settingsCubit: settingsCubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
          debugRecentSessions: [_recentSession('one')],
          shellKey: shellKey,
        ),
      );
      await _pumpUi(tester);
      final shell = shellKey.currentState!;
      shell.selectSession(
        const WorkspaceSessionSelection(
          sessionId: 'pending-browser',
          projectPath: '/Users/demo/project-one',
          provider: Provider.codex,
          isPending: true,
        ),
      );
      await _pumpUi(tester);
      var backs = 0;
      var completed = false;
      shell
          .showFileBrowser(
            builder: (close) => Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  key: const ValueKey('browser_test_dialog'),
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    builder: (_) => const Text('Browser child sheet'),
                  ),
                  child: const Text('Browser test'),
                ),
              ),
            ),
            back: (close) => () {
              backs++;
              close();
            },
          )
          .then((_) => completed = true);
      await _pumpUi(tester);
      final browserRect = tester.getRect(
        find.byKey(const ValueKey('workspace_browser_slot')),
      );
      final leftRect = tester.getRect(
        find.byKey(const ValueKey('workspace_list_slot')),
      );
      expect(browserRect.left, greaterThanOrEqualTo(leftRect.right));
      expect(browserRect.right, 1400);
      expect(NotificationService.instance.activeSessionId, isNull);
      await tester.tap(find.byKey(const ValueKey('browser_test_dialog')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Browser child sheet'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Browser child sheet'), findsNothing);
      expect(find.text('Browser test'), findsOneWidget);
      expect(backs, 0);
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await _pumpUi(tester);
      expect(
        tester
            .getRect(find.byKey(const ValueKey('workspace_browser_slot')))
            .width,
        390,
      );
      await tester.binding.handlePopRoute();
      await _pumpUi(tester);
      expect(backs, 1);
      expect(completed, true);
      expect(shell.selectedSession?.sessionId, 'pending-browser');
      expect(NotificationService.instance.activeSessionId, 'pending-browser');
      var switchedCompletion = false;
      shell
          .showFileBrowser(
            builder: (close) => const Scaffold(body: Text('Second browser')),
            back: (close) => close,
          )
          .then((_) => switchedCompletion = true);
      await _pumpUi(tester);
      shell.selectSession(
        const WorkspaceSessionSelection(
          sessionId: 'pending-other',
          projectPath: '/Users/demo/project-two',
          provider: Provider.codex,
          isPending: true,
        ),
      );
      await _pumpUi(tester);
      expect(find.text('Second browser'), findsNothing);
      expect(switchedCompletion, true);
    },
  );

  testWidgets('settings overlay back restores selected session root', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final bridge = _MockBridgeService();
    final settingsCubit = await _createSettingsCubit(bridge);
    final draftService = DraftService(await SharedPreferences.getInstance());
    final revenueCatService = _FakeRevenueCatService();
    final supportBannerService = await _createSupportBannerService();
    final shellKey = GlobalKey<WorkspaceShellScreenState>();

    await tester.pumpWidget(
      _buildWorkspaceApp(
        bridge: bridge,
        settingsCubit: settingsCubit,
        draftService: draftService,
        revenueCatService: revenueCatService,
        supportBannerService: supportBannerService,
        debugRecentSessions: [_recentSession('one')],
        shellKey: shellKey,
      ),
    );
    await _pumpUi(tester);

    shellKey.currentState!.selectSession(
      const WorkspaceSessionSelection(
        sessionId: 'pending-1',
        projectPath: '/Users/demo/project-one',
        provider: Provider.codex,
        isPending: true,
      ),
    );
    await _pumpUi(tester);

    expect(find.text('Creating session...'), findsOneWidget);
    expect(find.byKey(const ValueKey('session_back_button')), findsNothing);

    shellKey.currentState!.openSettingsCenter();
    await _pumpUi(tester);
    expect(find.text('Settings'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('embedded_settings_back_button')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey('embedded_settings_back_button')),
    );
    await _pumpUi(tester);
    expect(find.text('Creating session...'), findsOneWidget);
    expect(NotificationService.instance.activeSessionId, 'pending-1');
  });

  testWidgets('settings overlay back restores offline landing root', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final bridge = _MockBridgeService();
    final settingsCubit = await _createSettingsCubit(bridge);
    final draftService = DraftService(await SharedPreferences.getInstance());
    final revenueCatService = _FakeRevenueCatService();
    final supportBannerService = await _createSupportBannerService();
    final shellKey = GlobalKey<WorkspaceShellScreenState>();

    await tester.pumpWidget(
      _buildWorkspaceApp(
        bridge: bridge,
        settingsCubit: settingsCubit,
        draftService: draftService,
        revenueCatService: revenueCatService,
        supportBannerService: supportBannerService,
        shellKey: shellKey,
      ),
    );
    await _pumpUi(tester);

    shellKey.currentState!.openSettingsCenter();
    await _pumpUi(tester);

    expect(find.text('Settings'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('embedded_settings_back_button')),
    );
    await _pumpUi(tester);

    expect(
      find.text('Create a session from New in the left pane.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'opening gallery overlay replaces settings and back restores session root',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final bridge = _MockBridgeService();
      bridge.setGalleryImages([
        const GalleryImage(
          id: 'img-1',
          url: '/api/gallery/img-1',
          mimeType: 'image/png',
          projectPath: '/Users/demo/project-one',
          projectName: 'project-one',
          addedAt: '2025-01-01T00:00:00Z',
          sizeBytes: 100,
        ),
      ]);
      final settingsCubit = await _createSettingsCubit(bridge);
      final draftService = DraftService(await SharedPreferences.getInstance());
      final revenueCatService = _FakeRevenueCatService();
      final supportBannerService = await _createSupportBannerService();
      final shellKey = GlobalKey<WorkspaceShellScreenState>();

      await tester.pumpWidget(
        _buildWorkspaceApp(
          bridge: bridge,
          settingsCubit: settingsCubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
          debugRecentSessions: [_recentSession('one')],
          shellKey: shellKey,
        ),
      );
      await _pumpUi(tester);

      shellKey.currentState!.selectSession(
        const WorkspaceSessionSelection(
          sessionId: 'pending-1',
          projectPath: '/Users/demo/project-one',
          provider: Provider.codex,
          isPending: true,
        ),
      );
      await _pumpUi(tester);

      shellKey.currentState!.openSettingsCenter();
      await _pumpUi(tester);

      shellKey.currentState!.openGlobalGalleryCenter();
      await _pumpUi(tester);
      expect(
        find.byKey(const ValueKey('embedded_gallery_back_button')),
        findsOneWidget,
      );
      expect(find.textContaining('Gallery'), findsWidgets);

      await tester.tap(
        find.byKey(const ValueKey('embedded_gallery_back_button')),
      );
      await _pumpUi(tester);

      expect(find.text('Creating session...'), findsOneWidget);
      expect(NotificationService.instance.activeSessionId, 'pending-1');
    },
  );

  testWidgets(
    'opening gallery overlay replaces settings and back restores offline landing',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final bridge = _MockBridgeService();
      bridge.setGalleryImages([
        const GalleryImage(
          id: 'img-1',
          url: '/api/gallery/img-1',
          mimeType: 'image/png',
          projectPath: '/Users/demo/project-one',
          projectName: 'project-one',
          addedAt: '2025-01-01T00:00:00Z',
          sizeBytes: 100,
        ),
      ]);
      final settingsCubit = await _createSettingsCubit(bridge);
      final draftService = DraftService(await SharedPreferences.getInstance());
      final revenueCatService = _FakeRevenueCatService();
      final supportBannerService = await _createSupportBannerService();
      final shellKey = GlobalKey<WorkspaceShellScreenState>();

      await tester.pumpWidget(
        _buildWorkspaceApp(
          bridge: bridge,
          settingsCubit: settingsCubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
          shellKey: shellKey,
        ),
      );
      await _pumpUi(tester);

      shellKey.currentState!.openSettingsCenter();
      await _pumpUi(tester);

      shellKey.currentState!.openGlobalGalleryCenter();
      await _pumpUi(tester);

      expect(
        find.byKey(const ValueKey('embedded_gallery_back_button')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey('embedded_gallery_back_button')),
      );
      await _pumpUi(tester);

      expect(
        find.text('Create a session from New in the left pane.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'selecting another session while overlay is open clears overlay',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final bridge = _MockBridgeService();
      bridge.setGalleryImages([
        const GalleryImage(
          id: 'img-1',
          url: '/api/gallery/img-1',
          mimeType: 'image/png',
          projectPath: '/Users/demo/project-one',
          projectName: 'project-one',
          addedAt: '2025-01-01T00:00:00Z',
          sizeBytes: 100,
        ),
      ]);
      final settingsCubit = await _createSettingsCubit(bridge);
      final draftService = DraftService(await SharedPreferences.getInstance());
      final revenueCatService = _FakeRevenueCatService();
      final supportBannerService = await _createSupportBannerService();
      final shellKey = GlobalKey<WorkspaceShellScreenState>();

      await tester.pumpWidget(
        _buildWorkspaceApp(
          bridge: bridge,
          settingsCubit: settingsCubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
          debugRecentSessions: [_recentSession('one')],
          shellKey: shellKey,
        ),
      );
      await _pumpUi(tester);

      shellKey.currentState!.selectSession(
        const WorkspaceSessionSelection(
          sessionId: 'pending-1',
          projectPath: '/Users/demo/project-one',
          provider: Provider.codex,
          isPending: true,
        ),
      );
      await _pumpUi(tester);

      shellKey.currentState!.openGlobalGalleryCenter();
      await _pumpUi(tester);

      shellKey.currentState!.selectSession(
        const WorkspaceSessionSelection(
          sessionId: 'pending-2',
          projectPath: '/Users/demo/project-two',
          provider: Provider.codex,
          isPending: true,
        ),
      );
      await _pumpUi(tester);

      expect(find.text('Creating session...'), findsOneWidget);
      expect(NotificationService.instance.activeSessionId, 'pending-2');
      expect(
        find.byKey(const ValueKey('embedded_gallery_back_button')),
        findsNothing,
      );
    },
  );

  testWidgets('shows guided disconnected landing', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final bridge = _MockBridgeService(
      initialState: BridgeConnectionState.disconnected,
    );
    final settingsCubit = await _createSettingsCubit(bridge);
    final draftService = DraftService(await SharedPreferences.getInstance());
    final revenueCatService = _FakeRevenueCatService();
    final supportBannerService = await _createSupportBannerService();

    await tester.pumpWidget(
      _buildWorkspaceApp(
        bridge: bridge,
        settingsCubit: settingsCubit,
        draftService: draftService,
        revenueCatService: revenueCatService,
        supportBannerService: supportBannerService,
      ),
    );
    await _pumpUi(tester);

    expect(
      find.text(
        'Not connected to a Mac or PC. Connect from the left pane, or open the setup guide to set one up.',
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('workspace_setup_guide_button')),
      findsOneWidget,
    );
  });

  testWidgets(
    'connecting shows session skeleton and disconnect returns to machines',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final bridge = _MockBridgeService(
        initialState: BridgeConnectionState.disconnected,
      );
      final settingsCubit = await _createSettingsCubit(bridge);
      final draftService = DraftService(await SharedPreferences.getInstance());
      final revenueCatService = _FakeRevenueCatService();
      final supportBannerService = await _createSupportBannerService();

      await tester.pumpWidget(
        _buildWorkspaceApp(
          bridge: bridge,
          settingsCubit: settingsCubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await _pumpUi(tester);

      bridge.emitConnection(BridgeConnectionState.connecting);
      await _pumpUi(tester);

      expect(find.text('Loading sessions...'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('session_list_loading')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('disconnect_button')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('disconnect_button')));
      await _pumpUi(tester);

      expect(bridge.disconnectCalled, isTrue);
      expect(find.byKey(const ValueKey('session_list_loading')), findsNothing);
      expect(find.byType(ConnectForm), findsOneWidget);
    },
  );

  testWidgets('disconnecting while overlay is open clears overlay to landing', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final bridge = _MockBridgeService();
    final settingsCubit = await _createSettingsCubit(bridge);
    final draftService = DraftService(await SharedPreferences.getInstance());
    final revenueCatService = _FakeRevenueCatService();
    final supportBannerService = await _createSupportBannerService();
    final shellKey = GlobalKey<WorkspaceShellScreenState>();

    await tester.pumpWidget(
      _buildWorkspaceApp(
        bridge: bridge,
        settingsCubit: settingsCubit,
        draftService: draftService,
        revenueCatService: revenueCatService,
        supportBannerService: supportBannerService,
        shellKey: shellKey,
      ),
    );
    await _pumpUi(tester);

    shellKey.currentState!.openSettingsCenter();
    await _pumpUi(tester);
    expect(
      find.byKey(const ValueKey('embedded_settings_back_button')),
      findsOneWidget,
    );

    bridge.emitConnection(BridgeConnectionState.disconnected);
    await _pumpUi(tester);

    expect(
      find.byKey(const ValueKey('embedded_settings_back_button')),
      findsNothing,
    );
    expect(
      find.text(
        'Not connected to a Mac or PC. Connect from the left pane, or open the setup guide to set one up.',
      ),
      findsOneWidget,
    );
  });

  for (final sameTarget in [true, false]) {
    testWidgets(
      sameTarget
          ? 'same Bridge target preserves chat when reconnecting with a new token'
          : 'switching Bridge target disposes the old chat before reconnecting',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1400, 900));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final bridge = _MockBridgeService(
          lastUrl: 'ws://machine-a:8765?token=old',
        );
        final settingsCubit = await _createSettingsCubit(bridge);
        final shellKey = GlobalKey<WorkspaceShellScreenState>();
        await tester.pumpWidget(
          _buildWorkspaceApp(
            bridge: bridge,
            settingsCubit: settingsCubit,
            draftService: DraftService(await SharedPreferences.getInstance()),
            revenueCatService: _FakeRevenueCatService(),
            supportBannerService: await _createSupportBannerService(),
            shellKey: shellKey,
          ),
        );
        await _pumpUi(tester);
        const selection = WorkspaceSessionSelection(
          sessionId: 'old-machine-chat',
          projectPath: '/workspace/old-machine',
          provider: Provider.codex,
        );
        shellKey.currentState!.selectSession(selection);
        await _pumpUi(tester);
        expect(find.byType(CodexSessionScreen), findsOneWidget);
        bridge.emitConnection(BridgeConnectionState.disconnected);
        await _pumpUi(tester);

        final preparation = shellKey.currentState!.prepareForBridgeConnection(
          sameTarget
              ? 'ws://machine-a:8765/?token=new'
              : 'ws://machine-b:8765?token=new',
        );
        await _pumpUi(tester);
        await preparation;

        expect(
          shellKey.currentState!.selectedSession?.sessionId,
          sameTarget ? selection.sessionId : null,
        );
        expect(
          find.byType(CodexSessionScreen),
          sameTarget ? findsOneWidget : findsNothing,
        );
        bridge.sentMessages.clear();
        bridge.emitConnection(BridgeConnectionState.connected);
        await _pumpUi(tester);
        if (!sameTarget) {
          expect(
            bridge.sentMessages.where(
              (message) =>
                  jsonDecode(message.toJson())['sessionId'] ==
                  selection.sessionId,
            ),
            isEmpty,
          );
        }
      },
    );
  }

  testWidgets('keeps selected chat open through a long disconnect', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final bridge = _MockBridgeService();
    final settingsCubit = await _createSettingsCubit(bridge);
    final draftService = DraftService(await SharedPreferences.getInstance());
    final revenueCatService = _FakeRevenueCatService();
    final supportBannerService = await _createSupportBannerService();
    final shellKey = GlobalKey<WorkspaceShellScreenState>();
    const session = SessionInfo(
      id: 'reconnect-chat',
      provider: 'codex',
      projectPath: '/workspace/project-reconnect-chat',
      status: 'idle',
      createdAt: '2025-01-01T00:00:00Z',
      lastActivityAt: '2025-01-01T00:00:00Z',
      gitBranch: 'main',
      lastMessage: 'Waiting',
    );
    const selection = WorkspaceSessionSelection(
      sessionId: 'reconnect-chat',
      projectPath: '/workspace/project-reconnect-chat',
      provider: Provider.codex,
    );

    await tester.pumpWidget(
      _buildWorkspaceApp(
        bridge: bridge,
        settingsCubit: settingsCubit,
        draftService: draftService,
        revenueCatService: revenueCatService,
        supportBannerService: supportBannerService,
        shellKey: shellKey,
      ),
    );
    await _pumpUi(tester);

    bridge.emitSessions([session]);
    await _pumpUi(tester);
    shellKey.currentState!.selectSession(selection);
    await _pumpUi(tester);
    bridge.emitMessage(
      const HistoryMessage(
        messages: [
          UserInputMessage(text: 'Keep this conversation open on reconnect.'),
          AssistantServerMessage(
            message: AssistantMessage(
              id: 'reconnect-answer',
              role: 'assistant',
              model: 'gpt-5.5',
              content: [
                TextContent(
                  text:
                      'I will keep this chat open while the bridge reconnects.',
                ),
              ],
            ),
          ),
          StatusMessage(status: ProcessStatus.idle),
        ],
      ),
    );
    await _pumpUi(tester);
    expect(
      find.text(
        'I will keep this chat open while the bridge reconnects.',
        findRichText: true,
      ),
      findsOneWidget,
    );

    bridge.emitConnection(BridgeConnectionState.disconnected);
    await _pumpUi(tester);
    await tester.pump(const Duration(hours: 1));
    await _pumpUi(tester);

    expect(
      shellKey.currentState!.selectedSession?.sessionId,
      selection.sessionId,
    );
    expect(
      find.text(
        'I will keep this chat open while the bridge reconnects.',
        findRichText: true,
      ),
      findsOneWidget,
    );

    bridge.emitConnection(BridgeConnectionState.connected);
    await _pumpUi(tester);
    await tester.tap(find.byKey(const ValueKey('disconnect_button')));
    await _pumpUi(tester);

    expect(bridge.disconnectCalled, isTrue);
    expect(
      shellKey.currentState!.selectedSession?.sessionId,
      selection.sessionId,
    );
    expect(
      find.text(
        'I will keep this chat open while the bridge reconnects.',
        findRichText: true,
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'bridge update from settings disconnects and returns to machine list',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.binding.setSurfaceSize(const Size(1400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final machine = Machine(
        id: 'machine-1',
        name: 'Remote Mac',
        host: '100.64.0.1',
        sshEnabled: true,
        sshUsername: 'k9i',
      );
      final machineManagerService = _StaticMachineManagerService(
        statuses: [
          MachineWithStatus(
            machine: machine,
            status: MachineStatus.online,
            versionInfo: BridgeVersionInfo(
              version: olderThanRecommendedBridgeVersion,
            ),
          ),
        ],
        sshPassword: 'secret',
      );
      final sshService = _FakeSshStartupService(machineManagerService);
      final machineManagerCubit = MachineManagerCubit(
        machineManagerService,
        sshService,
      );
      final bridge = _MockBridgeService(lastUrl: 'ws://100.64.0.1:8765');
      final settingsCubit = _SeededSettingsCubit(
        await SharedPreferences.getInstance(),
        activeMachineId: 'machine-1',
      );
      final draftService = DraftService(await SharedPreferences.getInstance());
      final revenueCatService = _FakeRevenueCatService();
      final supportBannerService = await _createSupportBannerService();
      final shellKey = GlobalKey<WorkspaceShellScreenState>();

      await tester.pumpWidget(
        _buildWorkspaceApp(
          bridge: bridge,
          settingsCubit: settingsCubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
          shellKey: shellKey,
          machineManagerCubit: machineManagerCubit,
        ),
      );
      await _pumpUi(tester);

      shellKey.currentState!.openSettingsCenter(focusConnection: true);
      await _pumpUi(tester);
      expect(
        find.byKey(const ValueKey('settings_update_bridge_button')),
        findsOneWidget,
      );

      final updateButton = tester.widget<FilledButton>(
        find.byKey(const ValueKey('settings_update_bridge_button')),
      );
      updateButton.onPressed!();
      await tester.pump();

      expect(bridge.disconnectCalled, isTrue);
      expect(machineManagerCubit.state.updatingMachineId, 'machine-1');
      expect(
        find.byKey(const ValueKey('embedded_settings_back_button')),
        findsNothing,
      );
      expect(find.text('Macs & PCs'), findsOneWidget);

      machineManagerService.replaceStatuses([
        MachineWithStatus(
          machine: machine,
          status: MachineStatus.online,
          versionInfo: BridgeVersionInfo(version: recommendedBridgeVersion),
        ),
      ]);
      sshService.updateCompleter.complete(SshResult.success());
      await tester.pump();
      await tester.pump();

      await settingsCubit.close();
      await machineManagerCubit.close();
      machineManagerService.dispose();
      bridge.dispose();
    },
  );

  testWidgets(
    'real conversation retains draft, selection and Cubit across boundaries and settings',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final bridge = _MockBridgeService();
      final shellKey = GlobalKey<WorkspaceShellScreenState>();
      final drafts = DraftService(await SharedPreferences.getInstance());
      final imageBytes = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+ip1sAAAAASUVORK5CYII=',
      );
      drafts.saveImageDraft(
        'real',
        [(bytes: imageBytes, mimeType: 'image/png')],
        sketchDocuments: {0: 'retained sketch'},
      );
      await tester.pumpWidget(
        _buildWorkspaceApp(
          bridge: bridge,
          settingsCubit: await _createSettingsCubit(bridge),
          draftService: drafts,
          revenueCatService: _FakeRevenueCatService(),
          supportBannerService: await _createSupportBannerService(),
          shellKey: shellKey,
          platform: TargetPlatform.iOS,
        ),
      );
      await _pumpUi(tester);
      shellKey.currentState!.selectSession(
        const WorkspaceSessionSelection(
          sessionId: 'real',
          provider: Provider.codex,
          projectPath: '/tmp/workspace',
        ),
      );
      await _pumpUi(tester);
      bridge.emitMessage(const StatusMessage(status: ProcessStatus.idle));
      await _pumpUi(tester);
      final inputFinder = find.byKey(const ValueKey('message_input'));
      await tester.enterText(inputFinder, 'draft across widths');
      final input = tester.widget<TextField>(inputFinder);
      input.controller!.selection = const TextSelection(
        baseOffset: 3,
        extentOffset: 8,
      );
      final screen = tester.state(find.byType(CodexSessionScreen));
      final chat = tester
          .element(find.byType(ChatMessageList))
          .read<ChatSessionCubit>();
      final controller = tester
          .widget<ChatMessageList>(find.byType(ChatMessageList))
          .scrollController;
      for (final width in [861.0, 862.0, 430.0, 1400.0]) {
        await tester.binding.setSurfaceSize(Size(width, 900));
        await _pumpUi(tester);
        expect(tester.state(find.byType(CodexSessionScreen)), same(screen));
        expect(
          tester.element(find.byType(ChatMessageList)).read<ChatSessionCubit>(),
          same(chat),
        );
        expect(
          tester
              .widget<ChatMessageList>(find.byType(ChatMessageList))
              .scrollController,
          same(controller),
        );
        expect(
          tester.widget<TextField>(inputFinder).controller,
          same(input.controller),
        );
        expect(input.controller!.text, 'draft across widths');
        expect(
          tester
              .widget<ChatInputBar>(find.byType(ChatInputBar))
              .attachedImages
              .single
              .bytes,
          imageBytes,
        );
        expect(
          tester.widget<TextField>(inputFinder).focusNode!.hasFocus,
          isTrue,
        );
        expect(
          input.controller!.selection,
          const TextSelection(baseOffset: 3, extentOffset: 8),
        );
      }
      shellKey.currentState!.openGitPane(
        projectPath: '/tmp/workspace',
        sessionId: 'real',
      );
      await _pumpUi(tester);
      await tester.tap(inputFinder);
      await _pumpUi(tester);
      await tester.binding.setSurfaceSize(const Size(430, 900));
      await _pumpUi(tester);
      expect(tester.widget<TextField>(inputFinder).focusNode!.hasFocus, isTrue);
      expect(NotificationService.instance.activeSessionId, 'real');
      // A retained tool does not cover the pane the user was actually editing.
      expect(
        tester.hitTestOnBinding(tester.getCenter(inputFinder)).path,
        isNotEmpty,
      );
      shellKey.currentState!.closeToolPane();
      await _pumpUi(tester);
      await tester.pump(const Duration(milliseconds: 500));
      shellKey.currentState!.openGitPane(
        projectPath: '/tmp/workspace',
        sessionId: 'real',
      );
      await _pumpUi(tester);
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        tester.widget<TextField>(inputFinder).focusNode!.hasFocus,
        isFalse,
      );
      shellKey.currentState!.closeToolPane();
      await tester.pump();
      // The closing route remains painted while its native pop completes.
      final toolSlot = find.byKey(const ValueKey('workspace_tool_slot'));
      final toolOpacity = find
          .descendant(of: toolSlot, matching: find.byType(Opacity))
          .first;
      expect(tester.widget<Opacity>(toolOpacity).opacity, 1);
      await tester.pump(const Duration(milliseconds: 100));
      final paneStack = tester.widget<Stack>(
        find.ancestor(of: toolSlot, matching: find.byType(Stack)).first,
      );
      final toolIndex = paneStack.children.indexWhere(
        (child) => child.key == const ValueKey('workspace_tool_slot'),
      );
      final centerIndex = paneStack.children.indexWhere(
        (child) => child.key == const ValueKey('workspace_center_slot'),
      );
      expect(toolIndex, greaterThan(centerIndex));
      expect(
        tester.getTopLeft(find.byType(GitScreen)).dx,
        inExclusiveRange(0, 430),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await _pumpUi(tester);
      expect(tester.widget<TextField>(inputFinder).focusNode!.hasFocus, isTrue);
      shellKey.currentState!.openSettingsCenter();
      await _pumpUi(tester);
      expect(chat.isClosed, isFalse);
      await tester.binding.setSurfaceSize(const Size(430, 900));
      await _pumpUi(tester);
      shellKey.currentState!.popCenterOverlay();
      await _pumpUi(tester);
      expect(tester.state(find.byType(CodexSessionScreen)), same(screen));
      expect(
        tester.widget<TextField>(inputFinder).controller,
        same(input.controller),
      );
      expect(input.controller!.text, 'draft across widths');
      expect(tester.takeException(), isNull);
    },
  );

  for (final provider in [Provider.claude, Provider.codex]) {
    testWidgets(
      '$provider pending resolution and failure survive boundary crossings',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(430, 900));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final bridge = _MockBridgeService();
        final shellKey = GlobalKey<WorkspaceShellScreenState>();
        await tester.pumpWidget(
          _buildWorkspaceApp(
            bridge: bridge,
            settingsCubit: await _createSettingsCubit(bridge),
            draftService: DraftService(await SharedPreferences.getInstance()),
            revenueCatService: _FakeRevenueCatService(),
            supportBannerService: await _createSupportBannerService(),
            shellKey: shellKey,
            platform: TargetPlatform.iOS,
          ),
        );
        await _pumpUi(tester);
        shellKey.currentState!.selectSession(
          WorkspaceSessionSelection(
            sessionId: 'pending',
            provider: provider,
            isPending: true,
          ),
        );
        await _pumpUi(tester);
        await tester.binding.setSurfaceSize(const Size(1400, 900));
        await _pumpUi(tester);
        bridge.emitMessage(
          const SystemMessage(
            subtype: 'session_created',
            requestId: 'pending',
            sessionId: 'live',
          ),
        );
        await _pumpUi(tester);
        expect(shellKey.currentState!.liveSessionId, 'live');
        expect(NotificationService.instance.activeSessionId, 'live');
        shellKey.currentState!.openGitPane(
          projectPath: '/tmp/project',
          sessionId: 'live',
        );
        await _pumpUi(tester);
        final tool = tester.state(find.byType(GitScreen));
        await tester.binding.setSurfaceSize(const Size(430, 900));
        await _pumpUi(tester);
        expect(tester.state(find.byType(GitScreen)), same(tool));
        expect(NotificationService.instance.activeSessionId, isNull);
        await tester.binding.setSurfaceSize(const Size(1400, 900));
        await _pumpUi(tester);
        expect(tester.state(find.byType(GitScreen)), same(tool));
        expect(NotificationService.instance.activeSessionId, 'live');
        bridge.emitStopped('live');
        await _pumpUi(tester);
        expect(shellKey.currentState!.selectedSession, isNull);
        shellKey.currentState!.selectSession(
          WorkspaceSessionSelection(
            sessionId: 'failed',
            provider: provider,
            isPending: true,
          ),
        );
        await _pumpUi(tester);
        await tester.binding.setSurfaceSize(const Size(430, 900));
        await _pumpUi(tester);
        bridge.emitMessage(
          const ErrorMessage(message: 'creation failed', requestId: 'failed'),
        );
        await _pumpUi(tester);
        expect(shellKey.currentState!.selectedSession, isNull);
        expect(find.text('creation failed'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'direct routes, live-ID links and root overlays share one workspace owner',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final bridge = _MockBridgeService();
      final router = AppRouter();
      addTearDown(router.dispose);
      await tester.pumpWidget(
        _buildWorkspaceApp(
          bridge: bridge,
          settingsCubit: await _createSettingsCubit(bridge),
          draftService: DraftService(await SharedPreferences.getInstance()),
          revenueCatService: _FakeRevenueCatService(),
          supportBannerService: await _createSupportBannerService(),
          router: router,
          platform: TargetPlatform.iOS,
        ),
      );
      for (var frame = 0; frame < 6; frame++) {
        await _pumpUi(tester);
      }
      unawaited(
        router.push(
          CodexSessionRoute(sessionId: 'pending-link', isPending: true),
        ),
      );
      for (var frame = 0; frame < 6; frame++) {
        await _pumpUi(tester);
      }
      final shell = tester.state<WorkspaceShellScreenState>(
        find.byType(WorkspaceShellScreen),
      );
      expect(router.stack.map((page) => page.name), [AdaptiveHomeRoute.name]);
      final screen = tester.state(find.byType(CodexSessionScreen));
      bridge.emitMessage(
        const SystemMessage(
          subtype: 'session_created',
          requestId: 'pending-link',
          sessionId: 'live-link',
        ),
      );
      for (var frame = 0; frame < 6; frame++) {
        await _pumpUi(tester);
      }
      expect(shell.liveSessionId, 'live-link');
      expect(
        SessionRouteRegistry.instance
            .identityFor(router.stack.first)
            ?.sessionId,
        'live-link',
        reason: 'before overlay',
      );
      unawaited(router.push(SettingsRoute()));
      for (var frame = 0; frame < 6; frame++) {
        await _pumpUi(tester);
      }
      expect(NotificationService.instance.activeSessionId, isNull);
      expect(
        SessionRouteRegistry.instance
            .identityFor(router.stack.first)
            ?.sessionId,
        'live-link',
        reason: 'after overlay',
      );
      expect(
        SessionRouteRegistry.instance.identityFor(router.stack.first)?.provider,
        'codex',
      );
      expect(
        router.navigatorKey.currentState,
        isNotNull,
        reason: 'root navigator attached',
      );
      expect(
        SessionStackNavigation.revealStackedSession(
          router,
          sessionId: 'live-link',
          provider: 'codex',
        ),
        isTrue,
      );
      for (var frame = 0; frame < 6; frame++) {
        await _pumpUi(tester);
      }
      expect(router.stack.map((page) => page.name), [AdaptiveHomeRoute.name]);
      expect(tester.state(find.byType(CodexSessionScreen)), same(screen));
      expect(NotificationService.instance.activeSessionId, 'live-link');
      unawaited(router.push(CodexSessionRoute(sessionId: 'live-link')));
      for (var frame = 0; frame < 6; frame++) {
        await _pumpUi(tester);
      }
      expect(tester.state(find.byType(CodexSessionScreen)), same(screen));
      expect(router.stack.map((page) => page.name), [AdaptiveHomeRoute.name]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'cold direct route creates an adaptive home with a usable back destination',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final bridge = _MockBridgeService();
      final router = AppRouter();
      addTearDown(router.dispose);
      await tester.pumpWidget(
        _buildWorkspaceApp(
          bridge: bridge,
          settingsCubit: await _createSettingsCubit(bridge),
          draftService: DraftService(await SharedPreferences.getInstance()),
          revenueCatService: _FakeRevenueCatService(),
          supportBannerService: await _createSupportBannerService(),
          router: router,
          platform: TargetPlatform.iOS,
        ),
      );
      for (var frame = 0; frame < 6; frame++) {
        await _pumpUi(tester);
      }
      unawaited(
        router.replaceAll([
          ClaudeSessionRoute(sessionId: 'cold', isPending: true),
        ]),
      );
      for (var frame = 0; frame < 6; frame++) {
        await _pumpUi(tester);
      }
      final shell = tester.state<WorkspaceShellScreenState>(
        find.byType(WorkspaceShellScreen),
      );
      expect(shell.liveSessionId, 'cold');
      expect(router.stack.map((page) => page.name), [AdaptiveHomeRoute.name]);
      await tester.binding.handlePopRoute();
      for (var frame = 0; frame < 6; frame++) {
        await _pumpUi(tester);
      }
      expect(shell.selectedSession, isNull);
      expect(find.byType(SessionListScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'safe insets count once and never force an undersized multi-pane layout',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(left: 62, right: 62);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);
      await tester.binding.setSurfaceSize(const Size(874, 402));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final bridge = _MockBridgeService();
      final shellKey = GlobalKey<WorkspaceShellScreenState>();
      await tester.pumpWidget(
        _buildWorkspaceApp(
          bridge: bridge,
          settingsCubit: await _createSettingsCubit(bridge),
          draftService: DraftService(await SharedPreferences.getInstance()),
          revenueCatService: _FakeRevenueCatService(),
          supportBannerService: await _createSupportBannerService(),
          shellKey: shellKey,
          platform: TargetPlatform.iOS,
        ),
      );
      await _pumpUi(tester);
      shellKey.currentState!.selectSession(
        const WorkspaceSessionSelection(
          sessionId: 'safe',
          provider: Provider.codex,
          isPending: true,
        ),
      );
      shellKey.currentState!.openGitPane(
        projectPath: '/tmp/project',
        sessionId: 'safe',
      );
      await _pumpUi(tester);
      expect(shellKey.currentState!.isSinglePane, isTrue);
      expect(tester.getSize(find.byType(GitScreen)).width, 874);
      await tester.binding.setSurfaceSize(const Size(986, 900));
      await _pumpUi(tester);
      expect(shellKey.currentState!.isSinglePane, isFalse);
      expect(tester.getSize(find.byType(CodexSessionScreen)).width, 360);
      expect(
        MediaQuery.paddingOf(tester.element(find.byType(CodexSessionScreen)))
            .horizontal,
        0,
      );
      expect(
        MediaQuery.paddingOf(tester.element(find.byType(GitScreen))).left,
        0,
      );
      expect(
        MediaQuery.paddingOf(tester.element(find.byType(GitScreen))).right,
        62,
      );
      expect(
        MediaQuery.paddingOf(tester.element(find.byType(SessionListScreen)))
            .left,
        62,
      );
      expect(
        MediaQuery.paddingOf(tester.element(find.byType(SessionListScreen)))
            .right,
        0,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('adaptive home retains its shell between 861px and 862px', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(861, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final bridge = _MockBridgeService();
    await tester.pumpWidget(
      _buildWorkspaceApp(
        bridge: bridge,
        settingsCubit: await _createSettingsCubit(bridge),
        draftService: DraftService(await SharedPreferences.getInstance()),
        revenueCatService: _FakeRevenueCatService(),
        supportBannerService: await _createSupportBannerService(),
        debugRecentSessions: List.generate(
          30,
          (index) => _recentSession('session-$index'),
        ),
        adaptiveHome: true,
      ),
    );
    await _pumpUi(tester);
    expect(find.byType(WorkspaceShellScreen), findsOneWidget);
    final shell = tester.state<WorkspaceShellScreenState>(
      find.byType(WorkspaceShellScreen),
    );
    final list = tester.state(find.byType(SessionListScreen));
    bridge.emitRecentSessions(
      List.generate(30, (index) => _recentSession('session-$index')),
    );
    await _pumpUi(tester);
    expect(shell.isSinglePane, isTrue);
    final scrollable = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byKey(const ValueKey('session_list')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    final position = scrollable.position;
    expect(
      position.maxScrollExtent,
      greaterThan(300),
      reason: 'scrollable fixture',
    );
    position.jumpTo(300);
    await tester.pump(const Duration(milliseconds: 500));
    expect(position.pixels, closeTo(300, 1), reason: 'before resize');
    await _pumpUi(tester);
    await tester.binding.setSurfaceSize(const Size(862, 900));
    await _pumpUi(tester);
    expect(find.byType(WorkspaceShellScreen), findsOneWidget);
    expect(shell.isSinglePane, isFalse);
    expect(tester.state(find.byType(SessionListScreen)), same(list));
    await tester.binding.setSurfaceSize(const Size(861, 900));
    await _pumpUi(tester);
    expect(find.byType(WorkspaceShellScreen), findsOneWidget);
    expect(tester.state(find.byType(WorkspaceShellScreen)), same(shell));
    expect(tester.state(find.byType(SessionListScreen)), same(list));
    expect(shell.isSinglePane, isTrue);
    expect(scrollable.position, same(position));
    expect(position.pixels, closeTo(300, 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('862px keeps sessions while tools open, close and resize', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(862, 900));
    final bridge = _MockBridgeService();
    final settingsCubit = await _createSettingsCubit(bridge);
    final draftService = DraftService(await SharedPreferences.getInstance());
    final revenueCatService = _FakeRevenueCatService();
    final supportBannerService = await _createSupportBannerService();
    final shellKey = GlobalKey<WorkspaceShellScreenState>();
    await tester.pumpWidget(
      _buildWorkspaceApp(
        bridge: bridge,
        settingsCubit: settingsCubit,
        draftService: draftService,
        revenueCatService: revenueCatService,
        supportBannerService: supportBannerService,
        debugRecentSessions: [_recentSession('one')],
        shellKey: shellKey,
        platform: TargetPlatform.macOS,
      ),
    );
    await _pumpUi(tester);
    final list = find.byType(SessionListScreen);
    expect(list, findsOneWidget);
    expect(tester.getSize(list).width, 260);
    expect(shellKey.currentState!.canOpenToolPane, isTrue);
    shellKey.currentState!.openGitPane(projectPath: '/tmp/project');
    await _pumpUi(tester);
    expect(shellKey.currentState!.isLeftPaneVisible, isTrue);
    expect(list, findsOneWidget);
    expect(tester.takeException(), isNull);
    shellKey.currentState!.resizeRightPane(600, 862);
    await _pumpUi(tester);
    expect(tester.takeException(), isNull);
    shellKey.currentState!.closeToolPane();
    await _pumpUi(tester);
    expect(list, findsOneWidget);
    expect(find.byType(RecentSessionCard), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'lowered split threshold splits 773px and lets tools cover list',
    (tester) async {
      // iPad mini (A20 Pro) landscape Split View leaves 773pt for the app.
      await tester.binding.setSurfaceSize(const Size(773, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final bridge = _MockBridgeService();
      final settingsCubit = await _createSettingsCubit(bridge);
      final draftService = DraftService(await SharedPreferences.getInstance());
      final revenueCatService = _FakeRevenueCatService();
      final supportBannerService = await _createSupportBannerService();
      final shellKey = GlobalKey<WorkspaceShellScreenState>();
      await tester.pumpWidget(
        _buildWorkspaceApp(
          bridge: bridge,
          settingsCubit: settingsCubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
          debugRecentSessions: [_recentSession('one')],
          shellKey: shellKey,
          platform: TargetPlatform.macOS,
        ),
      );
      await _pumpUi(tester);
      final shell = shellKey.currentState!;
      final list = find.byType(SessionListScreen);
      final center = find.byKey(const ValueKey('workspace_center_slot'));
      final tool = find.byKey(const ValueKey('workspace_tool_slot'));
      expect(shell.isSinglePane, isTrue);
      expect(tester.getSize(list).width, 773);

      settingsCubit.setMultiPaneBreakpoint(768);
      await _pumpUi(tester);
      expect(shell.isSinglePane, isFalse);
      expect(shell.isLeftPaneVisible, isTrue);
      expect(tester.getSize(list).width, 260);
      expect(tester.getRect(center).left, 261);

      shell.openGitPane(projectPath: '/tmp/project');
      await _pumpUi(tester);
      expect(shell.isLeftPaneVisible, isFalse);
      expect(tester.getRect(center), const Rect.fromLTRB(0, 0, 532, 900));
      expect(tester.getSize(tool).width, 240);
      expect(
        tester
            .widgetList<IgnorePointer>(
              find.ancestor(of: list, matching: find.byType(IgnorePointer)),
            )
            .any((widget) => widget.ignoring),
        isTrue,
      );

      // Without the list, the tool can grow until the center reaches 360.
      shell.resizeRightPane(600, 773);
      await _pumpUi(tester);
      expect(tester.getSize(tool).width, 412);
      expect(tester.getSize(center).width, 360);

      shell.closeToolPane();
      await _pumpUi(tester);
      expect(shell.isLeftPaneVisible, isTrue);
      expect(tester.getRect(center).left, 261);
      expect(find.byType(RecentSessionCard), findsWidgets);

      settingsCubit.setMultiPaneBreakpoint(
        kWorkspaceDefaultMultiPaneBreakpoint,
      );
      await _pumpUi(tester);
      expect(shell.isSinglePane, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('opens session gallery in right pane', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final bridge = _MockBridgeService();
    bridge.setGalleryImages([
      const GalleryImage(
        id: 'img-1',
        url: '/api/gallery/img-1',
        mimeType: 'image/png',
        projectPath: '/Users/demo/project-one',
        projectName: 'project-one',
        sessionId: 'session-1',
        addedAt: '2025-01-01T00:00:00Z',
        sizeBytes: 100,
      ),
    ]);
    final settingsCubit = await _createSettingsCubit(bridge);
    final draftService = DraftService(await SharedPreferences.getInstance());
    final revenueCatService = _FakeRevenueCatService();
    final supportBannerService = await _createSupportBannerService();
    final shellKey = GlobalKey<WorkspaceShellScreenState>();

    await tester.pumpWidget(
      _buildWorkspaceApp(
        bridge: bridge,
        settingsCubit: settingsCubit,
        draftService: draftService,
        revenueCatService: revenueCatService,
        supportBannerService: supportBannerService,
        debugRecentSessions: [_recentSession('one')],
        shellKey: shellKey,
      ),
    );
    await _pumpUi(tester);

    shellKey.currentState!.openSessionGalleryPane(sessionId: 'session-1');
    await _pumpUi(tester);

    expect(
      find.byKey(const ValueKey('embedded_gallery_close_button')),
      findsOneWidget,
    );
  });

  testWidgets(
    'right pane hides for other sessions and restores when returning',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final bridge = _MockBridgeService();
      final settingsCubit = await _createSettingsCubit(bridge);
      final draftService = DraftService(await SharedPreferences.getInstance());
      final revenueCatService = _FakeRevenueCatService();
      final supportBannerService = await _createSupportBannerService();
      final shellKey = GlobalKey<WorkspaceShellScreenState>();

      await tester.pumpWidget(
        _buildWorkspaceApp(
          bridge: bridge,
          settingsCubit: settingsCubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
          shellKey: shellKey,
        ),
      );
      await _pumpUi(tester);

      shellKey.currentState!.selectSession(
        const WorkspaceSessionSelection(
          sessionId: 'session-a',
          projectPath: '/Users/demo/project-a',
          provider: Provider.codex,
          isPending: true,
        ),
      );
      shellKey.currentState!.openExplorePane(
        sessionId: 'session-a',
        projectPath: '/Users/demo/project-a',
        initialFiles: const ['lib/main.dart'],
      );
      await _pumpUi(tester);

      expect(
        find.byKey(const ValueKey('close_explore_pane_button')),
        findsOneWidget,
      );

      shellKey.currentState!.selectSession(
        const WorkspaceSessionSelection(
          sessionId: 'session-b',
          projectPath: '/Users/demo/project-b',
          provider: Provider.codex,
          isPending: true,
        ),
      );
      await _pumpUi(tester);

      expect(
        find.byKey(const ValueKey('close_explore_pane_button')),
        findsNothing,
      );

      shellKey.currentState!.selectSession(
        const WorkspaceSessionSelection(
          sessionId: 'session-a',
          projectPath: '/Users/demo/project-a',
          provider: Provider.codex,
          isPending: true,
        ),
      );
      await _pumpUi(tester);

      expect(
        find.byKey(const ValueKey('close_explore_pane_button')),
        findsOneWidget,
      );
    },
  );

  testWidgets('git right pane snapshot follows selected session', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final bridge = _MockBridgeService();
    final settingsCubit = await _createSettingsCubit(bridge);
    final draftService = DraftService(await SharedPreferences.getInstance());
    final revenueCatService = _FakeRevenueCatService();
    final supportBannerService = await _createSupportBannerService();
    final shellKey = GlobalKey<WorkspaceShellScreenState>();

    await tester.pumpWidget(
      _buildWorkspaceApp(
        bridge: bridge,
        settingsCubit: settingsCubit,
        draftService: draftService,
        revenueCatService: revenueCatService,
        supportBannerService: supportBannerService,
        shellKey: shellKey,
      ),
    );
    await _pumpUi(tester);

    shellKey.currentState!.selectSession(
      const WorkspaceSessionSelection(
        sessionId: 'session-a',
        projectPath: '/Users/demo/project-a',
        provider: Provider.codex,
        isPending: true,
      ),
    );
    shellKey.currentState!.openGitPane(
      projectPath: '/Users/demo/project-a',
      sessionId: 'session-a',
    );

    expect(
      shellKey.currentState!.isToolPaneOpen(
        'git:/Users/demo/project-a:session-a:',
      ),
      isTrue,
    );

    shellKey.currentState!.selectSession(
      const WorkspaceSessionSelection(
        sessionId: 'session-b',
        projectPath: '/Users/demo/project-b',
        provider: Provider.codex,
        isPending: true,
      ),
    );

    expect(
      shellKey.currentState!.isToolPaneOpen(
        'git:/Users/demo/project-a:session-a:',
      ),
      isFalse,
    );

    shellKey.currentState!.selectSession(
      const WorkspaceSessionSelection(
        sessionId: 'session-a',
        projectPath: '/Users/demo/project-a',
        provider: Provider.codex,
        isPending: true,
      ),
    );

    expect(
      shellKey.currentState!.isToolPaneOpen(
        'git:/Users/demo/project-a:session-a:',
      ),
      isTrue,
    );

    shellKey.currentState!.selectSession(
      const WorkspaceSessionSelection(
        sessionId: 'session-b',
        projectPath: '/Users/demo/project-b',
        provider: Provider.codex,
        isPending: true,
      ),
    );
    await _pumpUi(tester);
  });

  testWidgets(
    'right pane remembers one pane per session and forgets closed pane',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final bridge = _MockBridgeService();
      final settingsCubit = await _createSettingsCubit(bridge);
      final draftService = DraftService(await SharedPreferences.getInstance());
      final revenueCatService = _FakeRevenueCatService();
      final supportBannerService = await _createSupportBannerService();
      final shellKey = GlobalKey<WorkspaceShellScreenState>();

      await tester.pumpWidget(
        _buildWorkspaceApp(
          bridge: bridge,
          settingsCubit: settingsCubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
          shellKey: shellKey,
        ),
      );
      await _pumpUi(tester);

      shellKey.currentState!.selectSession(
        const WorkspaceSessionSelection(
          sessionId: 'session-a',
          projectPath: '/Users/demo/project-a',
          provider: Provider.codex,
          isPending: true,
        ),
      );
      shellKey.currentState!.openExplorePane(
        sessionId: 'session-a',
        projectPath: '/Users/demo/project-a',
        initialFiles: const ['lib/main.dart'],
      );
      await _pumpUi(tester);

      shellKey.currentState!.selectSession(
        const WorkspaceSessionSelection(
          sessionId: 'session-b',
          projectPath: '/Users/demo/project-b',
          provider: Provider.codex,
          isPending: true,
        ),
      );
      shellKey.currentState!.openSessionGalleryPane(sessionId: 'session-b');
      await _pumpUi(tester);

      expect(
        find.byKey(const ValueKey('embedded_gallery_close_button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('close_explore_pane_button')),
        findsNothing,
      );

      shellKey.currentState!.selectSession(
        const WorkspaceSessionSelection(
          sessionId: 'session-a',
          projectPath: '/Users/demo/project-a',
          provider: Provider.codex,
          isPending: true,
        ),
      );
      await _pumpUi(tester);

      expect(
        find.byKey(const ValueKey('close_explore_pane_button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('embedded_gallery_close_button')),
        findsNothing,
      );

      await tester.tap(find.byKey(const ValueKey('close_explore_pane_button')));
      await _pumpUi(tester);

      shellKey.currentState!.selectSession(
        const WorkspaceSessionSelection(
          sessionId: 'session-b',
          projectPath: '/Users/demo/project-b',
          provider: Provider.codex,
          isPending: true,
        ),
      );
      await _pumpUi(tester);
      expect(
        find.byKey(const ValueKey('embedded_gallery_close_button')),
        findsOneWidget,
      );

      shellKey.currentState!.selectSession(
        const WorkspaceSessionSelection(
          sessionId: 'session-a',
          projectPath: '/Users/demo/project-a',
          provider: Provider.codex,
          isPending: true,
        ),
      );
      await _pumpUi(tester);

      expect(
        find.byKey(const ValueKey('close_explore_pane_button')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('embedded_gallery_close_button')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'workspace keeps sessions visible without pane visibility buttons',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final bridge = _MockBridgeService();
      final settingsCubit = await _createSettingsCubit(bridge);
      final draftService = DraftService(await SharedPreferences.getInstance());
      final revenueCatService = _FakeRevenueCatService();
      final supportBannerService = await _createSupportBannerService();
      final shellKey = GlobalKey<WorkspaceShellScreenState>();

      await tester.pumpWidget(
        _buildWorkspaceApp(
          bridge: bridge,
          settingsCubit: settingsCubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
          shellKey: shellKey,
        ),
      );
      await _pumpUi(tester);

      shellKey.currentState!.selectSession(
        const WorkspaceSessionSelection(
          sessionId: 'pending-1',
          projectPath: '/Users/demo/project-one',
          provider: Provider.codex,
          isPending: true,
        ),
      );
      await _pumpUi(tester);

      expect(find.byType(SessionListScreen), findsOneWidget);
      expect(
        find.byKey(const ValueKey('collapse_left_pane_button')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('session_back_button')), findsNothing);
      expect(find.byKey(const ValueKey('show_left_pane_button')), findsNothing);
    },
  );

  testWidgets('macOS adaptive left pane hides pane title wordmark', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final bridge = _MockBridgeService();
    final settingsCubit = await _createSettingsCubit(bridge);
    final draftService = DraftService(await SharedPreferences.getInstance());
    final revenueCatService = _FakeRevenueCatService();
    final supportBannerService = await _createSupportBannerService();

    await tester.pumpWidget(
      _buildWorkspaceApp(
        bridge: bridge,
        settingsCubit: settingsCubit,
        draftService: draftService,
        revenueCatService: revenueCatService,
        supportBannerService: supportBannerService,
        platform: TargetPlatform.macOS,
      ),
    );
    await _pumpUi(tester);

    expect(find.byKey(const ValueKey('session_list_pane_title')), findsNothing);
  });

  testWidgets('non-mac adaptive left pane keeps pane title wordmark', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final bridge = _MockBridgeService();
    final settingsCubit = await _createSettingsCubit(bridge);
    final draftService = DraftService(await SharedPreferences.getInstance());
    final revenueCatService = _FakeRevenueCatService();
    final supportBannerService = await _createSupportBannerService();

    await tester.pumpWidget(
      _buildWorkspaceApp(
        bridge: bridge,
        settingsCubit: settingsCubit,
        draftService: draftService,
        revenueCatService: revenueCatService,
        supportBannerService: supportBannerService,
        platform: TargetPlatform.iOS,
      ),
    );
    await _pumpUi(tester);

    expect(
      find.byKey(const ValueKey('session_list_pane_title')),
      findsOneWidget,
    );
  });

  testWidgets(
    'selected running session remains highlighted while a popup menu is open',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final bridge = _MockBridgeService();
      final settingsCubit = await _createSettingsCubit(bridge);
      final draftService = DraftService(await SharedPreferences.getInstance());
      final revenueCatService = _FakeRevenueCatService();
      final supportBannerService = await _createSupportBannerService();
      final shellKey = GlobalKey<WorkspaceShellScreenState>();
      final session = _runningSession(
        id: 'session-1',
        provider: Provider.codex,
      );

      await tester.pumpWidget(
        _buildWorkspaceApp(
          bridge: bridge,
          settingsCubit: settingsCubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
          shellKey: shellKey,
        ),
      );
      await _pumpUi(tester);

      bridge.emitSessions([session]);
      await _pumpUi(tester);

      shellKey.currentState!.selectSession(
        const WorkspaceSessionSelection(
          sessionId: 'session-1',
          projectPath: '/Users/demo/project-session-1',
          provider: Provider.codex,
          isPending: true,
        ),
      );
      await _pumpUi(tester);

      expect(
        tester
            .widget<RunningSessionCard>(find.byType(RunningSessionCard))
            .isSelected,
        isTrue,
      );

      unawaited(
        showMenu<void>(
          context: tester.element(find.byType(WorkspaceShellScreen)),
          position: const RelativeRect.fromLTRB(120, 120, 0, 0),
          items: const [PopupMenuItem<void>(child: Text('Menu item'))],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(
        tester
            .widget<RunningSessionCard>(find.byType(RunningSessionCard))
            .isSelected,
        isTrue,
      );
    },
  );

  testWidgets(
    'selected running session remains highlighted while a modal sheet is open',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final bridge = _MockBridgeService();
      final settingsCubit = await _createSettingsCubit(bridge);
      final draftService = DraftService(await SharedPreferences.getInstance());
      final revenueCatService = _FakeRevenueCatService();
      final supportBannerService = await _createSupportBannerService();
      final shellKey = GlobalKey<WorkspaceShellScreenState>();
      final session = _runningSession(
        id: 'session-1',
        provider: Provider.codex,
      );

      await tester.pumpWidget(
        _buildWorkspaceApp(
          bridge: bridge,
          settingsCubit: settingsCubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
          shellKey: shellKey,
        ),
      );
      await _pumpUi(tester);

      bridge.emitSessions([session]);
      await _pumpUi(tester);

      shellKey.currentState!.selectSession(
        const WorkspaceSessionSelection(
          sessionId: 'session-1',
          projectPath: '/Users/demo/project-session-1',
          provider: Provider.codex,
          isPending: true,
        ),
      );
      await _pumpUi(tester);

      unawaited(
        showModalBottomSheet<void>(
          context: tester.element(find.byType(WorkspaceShellScreen)),
          builder: (_) => const SizedBox(height: 120),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        tester
            .widget<RunningSessionCard>(find.byType(RunningSessionCard))
            .isSelected,
        isTrue,
      );
    },
  );

  testWidgets(
    'stopping selected running session clears center pane in workspace layout',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final bridge = _MockBridgeService();
      final settingsCubit = await _createSettingsCubit(bridge);
      final draftService = DraftService(await SharedPreferences.getInstance());
      final revenueCatService = _FakeRevenueCatService();
      final supportBannerService = await _createSupportBannerService();
      final shellKey = GlobalKey<WorkspaceShellScreenState>();
      final session = _runningSession(
        id: 'session-1',
        provider: Provider.codex,
      );

      await tester.pumpWidget(
        _buildWorkspaceApp(
          bridge: bridge,
          settingsCubit: settingsCubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
          shellKey: shellKey,
        ),
      );
      await _pumpUi(tester);

      bridge.emitSessions([session]);
      await _pumpUi(tester);

      shellKey.currentState!.selectSession(
        const WorkspaceSessionSelection(
          sessionId: 'session-1',
          projectPath: '/Users/demo/project-session-1',
          provider: Provider.codex,
          isPending: true,
        ),
      );
      await _pumpUi(tester);

      expect(find.text('Creating session...'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('running_session_stop_button')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey('running_session_stop_button')),
      );
      await _pumpUi(tester);

      expect(find.text('Creating session...'), findsNothing);
      expect(find.text('Select a session in the left pane.'), findsOneWidget);
      expect(NotificationService.instance.activeSessionId, isNull);
    },
  );

  testWidgets(
    'stopping an actively working session asks for confirmation before stopping',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final bridge = _MockBridgeService();
      final settingsCubit = await _createSettingsCubit(bridge);
      final draftService = DraftService(await SharedPreferences.getInstance());
      final revenueCatService = _FakeRevenueCatService();
      final supportBannerService = await _createSupportBannerService();
      final shellKey = GlobalKey<WorkspaceShellScreenState>();
      final session = SessionInfo(
        id: 'working-1',
        provider: Provider.claude.value,
        projectPath: '/Users/demo/project-working-1',
        status: 'running',
        createdAt: '2025-01-01T00:00:00Z',
        lastActivityAt: '2025-01-01T00:00:00Z',
        gitBranch: 'main',
        lastMessage: 'Working on task',
      );

      await tester.pumpWidget(
        _buildWorkspaceApp(
          bridge: bridge,
          settingsCubit: settingsCubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
          shellKey: shellKey,
        ),
      );
      await _pumpUi(tester);

      bridge.emitSessions([session]);
      await _pumpUi(tester);

      await tester.tap(
        find.byKey(const ValueKey('running_session_stop_button')),
      );
      await _pumpUi(tester);

      expect(
        find.byKey(const ValueKey('confirm_stop_session_button')),
        findsOneWidget,
      );
      expect(bridge.stoppedSessionIds, isEmpty);

      await tester.tap(
        find.byKey(const ValueKey('cancel_stop_session_button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.byKey(const ValueKey('confirm_stop_session_button')),
        findsNothing,
      );
      expect(bridge.stoppedSessionIds, isEmpty);

      await tester.tap(
        find.byKey(const ValueKey('running_session_stop_button')),
      );
      await _pumpUi(tester);

      await tester.tap(
        find.byKey(const ValueKey('confirm_stop_session_button')),
      );
      await _pumpUi(tester);

      expect(bridge.stoppedSessionIds, ['working-1']);
    },
  );

  testWidgets(
    'stopping an idle session with running background tasks asks for confirmation',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final bridge = _MockBridgeService();
      final settingsCubit = await _createSettingsCubit(bridge);
      final draftService = DraftService(await SharedPreferences.getInstance());
      final revenueCatService = _FakeRevenueCatService();
      final supportBannerService = await _createSupportBannerService();
      final shellKey = GlobalKey<WorkspaceShellScreenState>();
      final session = SessionInfo(
        id: 'bg-1',
        provider: Provider.claude.value,
        projectPath: '/Users/demo/project-bg-1',
        status: 'idle',
        backgroundTaskCount: 2,
        createdAt: '2025-01-01T00:00:00Z',
        lastActivityAt: '2025-01-01T00:00:00Z',
        gitBranch: 'main',
        lastMessage: 'Background task running',
      );

      await tester.pumpWidget(
        _buildWorkspaceApp(
          bridge: bridge,
          settingsCubit: settingsCubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
          shellKey: shellKey,
        ),
      );
      await _pumpUi(tester);

      bridge.emitSessions([session]);
      await _pumpUi(tester);

      await tester.tap(
        find.byKey(const ValueKey('running_session_stop_button')),
      );
      await _pumpUi(tester);

      expect(
        find.byKey(const ValueKey('confirm_stop_session_button')),
        findsOneWidget,
      );
      expect(find.textContaining('background tasks'), findsOneWidget);
      expect(bridge.stoppedSessionIds, isEmpty);

      await tester.tap(
        find.byKey(const ValueKey('confirm_stop_session_button')),
      );
      await _pumpUi(tester);

      expect(bridge.stoppedSessionIds, ['bg-1']);
    },
  );

  testWidgets(
    'swiping a working session stops it immediately without a confirmation dialog',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final bridge = _MockBridgeService();
      final settingsCubit = await _createSettingsCubit(bridge);
      final draftService = DraftService(await SharedPreferences.getInstance());
      final revenueCatService = _FakeRevenueCatService();
      final supportBannerService = await _createSupportBannerService();
      final shellKey = GlobalKey<WorkspaceShellScreenState>();
      final session = SessionInfo(
        id: 'swipe-working-1',
        provider: Provider.claude.value,
        projectPath: '/Users/demo/project-swipe-working-1',
        status: 'running',
        backgroundTaskCount: 1,
        createdAt: '2025-01-01T00:00:00Z',
        lastActivityAt: '2025-01-01T00:00:00Z',
        gitBranch: 'main',
        lastMessage: 'Working on task',
      );

      await tester.pumpWidget(
        _buildWorkspaceApp(
          bridge: bridge,
          settingsCubit: settingsCubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
          shellKey: shellKey,
        ),
      );
      await _pumpUi(tester);

      bridge.emitSessions([session]);
      await _pumpUi(tester);

      await tester.drag(
        find.byKey(const ValueKey('running_session_swipe-working-1')),
        const Offset(-200, 0),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final swipeStop = find.byKey(
        const ValueKey('running_session_swipe_stop_swipe-working-1'),
      );
      expect(swipeStop, findsOneWidget);

      await tester.tap(swipeStop);
      await _pumpUi(tester);

      expect(
        find.byKey(const ValueKey('confirm_stop_session_button')),
        findsNothing,
      );
      expect(bridge.stoppedSessionIds, ['swipe-working-1']);
    },
  );

  testWidgets('remote stopped notification clears selected workspace session', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final bridge = _MockBridgeService();
    final settingsCubit = await _createSettingsCubit(bridge);
    final draftService = DraftService(await SharedPreferences.getInstance());
    final revenueCatService = _FakeRevenueCatService();
    final supportBannerService = await _createSupportBannerService();
    final shellKey = GlobalKey<WorkspaceShellScreenState>();

    await tester.pumpWidget(
      _buildWorkspaceApp(
        bridge: bridge,
        settingsCubit: settingsCubit,
        draftService: draftService,
        revenueCatService: revenueCatService,
        supportBannerService: supportBannerService,
        shellKey: shellKey,
      ),
    );
    await _pumpUi(tester);

    shellKey.currentState!.selectSession(
      const WorkspaceSessionSelection(
        sessionId: 'session-remote',
        projectPath: '/Users/demo/project-remote',
        provider: Provider.codex,
        isPending: true,
      ),
    );
    await _pumpUi(tester);

    expect(find.text('Creating session...'), findsOneWidget);

    bridge.emitStopped('session-remote');
    await _pumpUi(tester);

    expect(find.text('Creating session...'), findsNothing);
    expect(
      find.text('Create a session from New in the left pane.'),
      findsOneWidget,
    );
  });

  testWidgets('disconnected connect form opens setup guide in center pane', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final bridge = _MockBridgeService(
      initialState: BridgeConnectionState.disconnected,
    );
    final settingsCubit = await _createSettingsCubit(bridge);
    final draftService = DraftService(await SharedPreferences.getInstance());
    final revenueCatService = _FakeRevenueCatService();
    final supportBannerService = await _createSupportBannerService();

    await tester.pumpWidget(
      _buildWorkspaceApp(
        bridge: bridge,
        settingsCubit: settingsCubit,
        draftService: draftService,
        revenueCatService: revenueCatService,
        supportBannerService: supportBannerService,
      ),
    );
    await _pumpUi(tester);

    await tester.ensureVisible(
      find.byKey(const ValueKey('setup_guide_button')),
    );
    await tester.tap(find.byKey(const ValueKey('setup_guide_button')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('embedded_setup_guide_back_button')),
      findsOneWidget,
    );
  });

  testWidgets('offline landing setup guide button opens center overlay', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final bridge = _MockBridgeService(
      initialState: BridgeConnectionState.disconnected,
    );
    final settingsCubit = await _createSettingsCubit(bridge);
    final draftService = DraftService(await SharedPreferences.getInstance());
    final revenueCatService = _FakeRevenueCatService();
    final supportBannerService = await _createSupportBannerService();

    await tester.pumpWidget(
      _buildWorkspaceApp(
        bridge: bridge,
        settingsCubit: settingsCubit,
        draftService: draftService,
        revenueCatService: revenueCatService,
        supportBannerService: supportBannerService,
      ),
    );
    await _pumpUi(tester);

    await tester.tap(
      find.byKey(const ValueKey('workspace_setup_guide_button')),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('embedded_setup_guide_back_button')),
      findsOneWidget,
    );
  });

  testWidgets('embedded setup guide back skip and done restore offline root', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final bridge = _MockBridgeService(
      initialState: BridgeConnectionState.disconnected,
    );
    final settingsCubit = await _createSettingsCubit(bridge);
    final draftService = DraftService(await SharedPreferences.getInstance());
    final revenueCatService = _FakeRevenueCatService();
    final supportBannerService = await _createSupportBannerService();

    Future<void> expectOfflineRoot() async {
      await _pumpUi(tester);
      expect(
        find.text(
          'Not connected to a Mac or PC. Connect from the left pane, or open the setup guide to set one up.',
        ),
        findsOneWidget,
      );
    }

    await tester.pumpWidget(
      _buildWorkspaceApp(
        bridge: bridge,
        settingsCubit: settingsCubit,
        draftService: draftService,
        revenueCatService: revenueCatService,
        supportBannerService: supportBannerService,
      ),
    );
    await expectOfflineRoot();

    await tester.tap(
      find.byKey(const ValueKey('workspace_setup_guide_button')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('embedded_setup_guide_back_button')),
    );
    await expectOfflineRoot();

    await tester.tap(
      find.byKey(const ValueKey('workspace_setup_guide_button')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('guide_skip_button')));
    await expectOfflineRoot();

    await tester.tap(
      find.byKey(const ValueKey('workspace_setup_guide_button')),
    );
    await tester.pumpAndSettle();
    // The guide is one page shorter on macOS, where the app runs the Bridge.
    while (find
        .byKey(const ValueKey('guide_next_button'))
        .evaluate()
        .isNotEmpty) {
      await tester.tap(find.byKey(const ValueKey('guide_next_button')));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(const ValueKey('guide_done_button')));
    await expectOfflineRoot();
  });

  group('compact list pane covered by a chat', () {
    Future<
      ({
        _MockBridgeService bridge,
        GlobalKey<WorkspaceShellScreenState> shellKey,
        _StaticMachineManagerService machines,
      })
    >
    pumpShell(WidgetTester tester, Size size) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final bridge = _MockBridgeService(lastUrl: 'ws://192.168.1.20:8765');
      final settingsCubit = await _createSettingsCubit(bridge);
      final draftService = DraftService(await SharedPreferences.getInstance());
      final revenueCatService = _FakeRevenueCatService();
      final supportBannerService = await _createSupportBannerService();
      final shellKey = GlobalKey<WorkspaceShellScreenState>();
      final machines = _StaticMachineManagerService();
      await tester.pumpWidget(
        _buildWorkspaceApp(
          bridge: bridge,
          settingsCubit: settingsCubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
          shellKey: shellKey,
          machineManagerCubit: MachineManagerCubit(machines, null),
        ),
      );
      await _pumpUi(tester);
      return (bridge: bridge, shellKey: shellKey, machines: machines);
    }

    const selection = WorkspaceSessionSelection(
      sessionId: 'covering-chat',
      projectPath: '/Users/demo/project-covering-chat',
      provider: Provider.codex,
      isPending: true,
    );

    testWidgets(
      'skips list rebuilds while covered and shows current data after back',
      (tester) async {
        final (:bridge, :shellKey, :machines) = await pumpShell(
          tester,
          const Size(390, 844),
        );
        shellKey.currentState!.selectSession(selection);
        await _pumpUi(tester);

        final homeFinder = find.byType(HomeContent);
        final homeBefore = tester.widget<HomeContent>(homeFinder);
        final homeElement = tester.element(homeFinder);
        expect(find.byType(RunningSessionCard), findsNothing);

        bridge.emitSessions([_runningSession(id: 'background')]);
        await _pumpUi(tester);

        // The covered list was not rebuilt: same HomeContent instance and no
        // card for the new running session yet.
        expect(
          identical(tester.widget<HomeContent>(homeFinder), homeBefore),
          isTrue,
        );
        expect(find.byType(RunningSessionCard), findsNothing);
        // Unseen tracking still follows active sessions while covered.
        expect(
          homeElement.read<UnseenSessionsCubit>().state,
          contains('background'),
        );

        // The connection listener still runs while covered.
        final requestsBefore = bridge.sessionListRequests;
        bridge.emitConnection(BridgeConnectionState.reconnecting);
        await _pumpUi(tester);
        bridge.emitConnection(BridgeConnectionState.connected);
        await _pumpUi(tester);
        expect(bridge.sessionListRequests, greaterThan(requestsBefore));
        expect(machines.markedConnected, contains('192.168.1.20:8765'));
        expect(
          identical(tester.widget<HomeContent>(homeFinder), homeBefore),
          isTrue,
        );

        await tester.binding.handlePopRoute();
        await tester.pump(const Duration(milliseconds: 400));
        await _pumpUi(tester);

        expect(shellKey.currentState!.selectedSession, isNull);
        expect(find.byType(RunningSessionCard), findsOneWidget);
        expect(
          tester
              .widget<RunningSessionCard>(find.byType(RunningSessionCard))
              .isUnseen,
          isTrue,
        );
        // Same element: the list was updated in place, not remounted, so
        // scroll offset and HomeContent state survive.
        expect(identical(tester.element(homeFinder), homeElement), isTrue);

        // Updates keep flowing normally once visible again.
        bridge.emitSessions([
          _runningSession(id: 'background'),
          _runningSession(id: 'second'),
        ]);
        await _pumpUi(tester);
        expect(find.byType(RunningSessionCard), findsNWidgets(2));
      },
    );

    testWidgets('hides a keyboard left up when the chat closes', (
      tester,
    ) async {
      final (bridge: _, :shellKey, machines: _) = await pumpShell(
        tester,
        const Size(390, 844),
      );
      shellKey.currentState!.selectSession(selection);
      await _pumpUi(tester);

      // The chat's text field is gone, but the on-screen keyboard stays up.
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      tester.testTextInput.log.clear();

      shellKey.currentState!.clearSelectedSession();
      await _pumpUi(tester);

      expect(
        tester.testTextInput.log.any((call) => call.method == 'TextInput.hide'),
        isTrue,
      );
    });

    testWidgets('wide list scroll keeps the center pane keyboard', (
      tester,
    ) async {
      final (:bridge, :shellKey, machines: _) = await pumpShell(
        tester,
        const Size(1200, 900),
      );
      bridge.emitRecentSessions([
        for (var i = 0; i < 30; i++) _recentSession('recent-$i'),
      ]);
      shellKey.currentState!.openSettingsCenter();
      await _pumpUi(tester);

      await tester.tap(find.byKey(const ValueKey('settings_search_field')));
      await tester.pump();
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await tester.pump();
      final field = tester.widget<EditableText>(
        find.descendant(
          of: find.byKey(const ValueKey('settings_search_field')),
          matching: find.byType(EditableText),
        ),
      );
      expect(field.focusNode.hasFocus, isTrue);
      tester.testTextInput.log.clear();

      await tester.drag(
        find.byKey(const ValueKey('session_list')),
        const Offset(0, -200),
      );
      await _pumpUi(tester);

      expect(field.focusNode.hasFocus, isTrue);
      expect(
        tester.testTextInput.log.any((call) => call.method == 'TextInput.hide'),
        isFalse,
      );
    });

    testWidgets('keeps the list live while a back swipe reveals it', (
      tester,
    ) async {
      final (:bridge, :shellKey, machines: _) = await pumpShell(
        tester,
        const Size(390, 844),
      );
      shellKey.currentState!.selectSession(selection);
      await _pumpUi(tester);

      final homeFinder = find.byType(HomeContent);
      final homeElement = tester.element(homeFinder);
      final centerNavigator = tester.state<NavigatorState>(
        find
            .descendant(
              of: find.byKey(const ValueKey('workspace_center_slot')),
              matching: find.byType(Navigator),
            )
            .first,
      );
      bool listTickersEnabled() => TickerMode.valuesOf(homeElement).enabled;

      bridge.emitSessions([_runningSession(id: 'background')]);
      await _pumpUi(tester);
      expect(find.byType(RunningSessionCard), findsNothing);
      expect(listTickersEnabled(), isFalse);

      // Start an interactive back swipe (as the Cupertino back gesture does).
      centerNavigator.didStartUserGesture();
      await _pumpUi(tester);

      expect(
        shellKey.currentState!.selectedSession?.sessionId,
        selection.sessionId,
      );
      expect(find.byType(RunningSessionCard), findsOneWidget);
      expect(listTickersEnabled(), isTrue);

      // Updates during the drag are shown live.
      bridge.emitSessions([
        _runningSession(id: 'background'),
        _runningSession(id: 'second'),
      ]);
      await _pumpUi(tester);
      expect(find.byType(RunningSessionCard), findsNWidgets(2));

      // A cancelled swipe re-applies the gate.
      centerNavigator.didStopUserGesture();
      await _pumpUi(tester);
      expect(listTickersEnabled(), isFalse);
      final homeAfterCancel = tester.widget<HomeContent>(homeFinder);
      bridge.emitSessions([_runningSession(id: 'background')]);
      await _pumpUi(tester);
      expect(
        identical(tester.widget<HomeContent>(homeFinder), homeAfterCancel),
        isTrue,
      );
      expect(find.byType(RunningSessionCard), findsNWidgets(2));
      expect(identical(tester.element(homeFinder), homeElement), isTrue);
    });

    testWidgets('wide layout keeps updating the list while a chat is open', (
      tester,
    ) async {
      final (:bridge, :shellKey, machines: _) = await pumpShell(
        tester,
        const Size(1400, 900),
      );
      shellKey.currentState!.selectSession(selection);
      await _pumpUi(tester);

      bridge.emitSessions([_runningSession(id: 'background')]);
      await _pumpUi(tester);

      expect(find.byType(RunningSessionCard), findsOneWidget);
    });
  });

  group('connect deep links', () {
    Future<void> pumpRouterApp(
      WidgetTester tester,
      ValueNotifier<ConnectionParams?> notifier,
    ) async {
      await tester.binding.setSurfaceSize(const Size(1400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final bridge = _MockBridgeService(
        initialState: BridgeConnectionState.disconnected,
      );
      final settingsCubit = await _createSettingsCubit(bridge);
      final draftService = DraftService(await SharedPreferences.getInstance());
      final revenueCatService = _FakeRevenueCatService();
      final supportBannerService = await _createSupportBannerService();

      await tester.pumpWidget(
        _buildWorkspaceApp(
          bridge: bridge,
          settingsCubit: settingsCubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
          router: AppRouter(),
          connectDeepLinkNotifier: notifier,
        ),
      );
      await _pumpUi(tester);
    }

    Future<void> expectConnectAttempted(
      WidgetTester tester,
      ValueNotifier<ConnectionParams?> notifier,
    ) async {
      // The fake health check fails in tests, so a connection attempt
      // surfaces the "Server Unreachable" setup guide dialog.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Server Unreachable'), findsOneWidget);
      expect(notifier.value, isNull);
    }

    testWidgets('desktop add-machine opens the one-field sheet, which checks '
        'the target and offers the full form', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final notifier = ValueNotifier<ConnectionParams?>(null);
      addTearDown(notifier.dispose);
      await pumpRouterApp(tester, notifier);

      Future<void> openAddMachine() async {
        final add = find.byKey(
          const ValueKey('onboarding_manual_add_machine_button'),
        );
        await tester.ensureVisible(add);
        await tester.tap(add);
        await tester.pumpAndSettle();
      }

      await openAddMachine();
      expect(find.byKey(const ValueKey('quick_connect_sheet')), findsOneWidget);
      expect(find.byType(MachineEditSheet), findsNothing);

      // The health check fails in tests, so the sheet stays open with an
      // error instead of connecting.
      await tester.enterText(
        find.byKey(const ValueKey('quick_connect_input')),
        '127.0.0.1:9',
      );
      await tester.tap(
        find.byKey(const ValueKey('quick_connect_submit_button')),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('quick_connect_error')), findsOneWidget);
      expect(find.text('Server Unreachable'), findsNothing);

      await tester.tap(
        find.byKey(const ValueKey('quick_connect_advanced_button')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('quick_connect_sheet')), findsNothing);
      expect(find.byType(MachineEditSheet), findsOneWidget);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('link received while the session list is mounted connects', (
      tester,
    ) async {
      final notifier = ValueNotifier<ConnectionParams?>(null);
      addTearDown(notifier.dispose);
      await pumpRouterApp(tester, notifier);
      expect(find.text('Server Unreachable'), findsNothing);

      notifier.value = ConnectionParams(serverUrl: 'ws://127.0.0.1:9');
      await _pumpUi(tester);

      await expectConnectAttempted(tester, notifier);
    });

    testWidgets('link received before the session list mounted connects', (
      tester,
    ) async {
      final notifier = ValueNotifier<ConnectionParams?>(
        ConnectionParams(serverUrl: 'ws://127.0.0.1:9'),
      );
      addTearDown(notifier.dispose);
      await pumpRouterApp(tester, notifier);

      await expectConnectAttempted(tester, notifier);
    });
  });
}
