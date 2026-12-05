import 'dart:async';

import 'package:ccpocket/features/session_list/state/recent_session_filters.dart';
import 'package:ccpocket/features/session_list/state/session_list_cubit.dart';
import 'package:ccpocket/features/session_list/state/session_list_state.dart';
import 'package:ccpocket/features/session_list/widgets/home_content.dart';
import 'package:ccpocket/features/session_list/widgets/running_sessions_header.dart';
import 'package:ccpocket/features/session_list/widgets/session_filter_bar.dart';
import 'package:ccpocket/features/session_list/widgets/session_list_loading_view.dart';
import 'package:ccpocket/models/messages.dart';
import 'package:ccpocket/models/offline_pending_action.dart';
import 'package:ccpocket/l10n/app_localizations.dart';
import 'package:ccpocket/l10n/app_localizations_delegates.dart';
import 'package:ccpocket/services/bridge_service.dart';
import 'package:ccpocket/services/draft_service.dart';
import 'package:ccpocket/services/in_app_review_service.dart';
import 'package:ccpocket/services/revenuecat_service.dart';
import 'package:ccpocket/services/support_banner_service.dart';
import 'package:ccpocket/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Minimal mock for BridgeService that satisfies SessionListCubit.
class _MockBridgeService extends BridgeService {
  final _recentSessionsController =
      StreamController<List<RecentSession>>.broadcast();
  final _projectHistoryController = StreamController<List<String>>.broadcast();

  @override
  Stream<List<RecentSession>> get recentSessionsStream =>
      _recentSessionsController.stream;

  @override
  Stream<List<String>> get projectHistoryStream =>
      _projectHistoryController.stream;

  @override
  bool get recentSessionsHasMore => false;

  @override
  String? get currentProjectFilter => null;

  @override
  void switchProjectFilter(String? projectPath, {int pageSize = 20}) {}

  @override
  void requestSessionList() {}

  @override
  void requestRecentSessions({int? limit, int? offset, String? projectPath}) {}

  @override
  void requestProjectHistory() {}

  @override
  void send(ClientMessage message) {}

  @override
  void dispose() {
    _recentSessionsController.close();
    _projectHistoryController.close();
  }
}

RecentSession _session({
  required String id,
  String projectPath = '/home/user/project-a',
  SessionWorkspaceInfo? workspace,
  String modified = '2025-01-01T00:00:00Z',
  String? lastPrompt,
  RecentSessionSearchMatch? searchMatch,
}) {
  return RecentSession(
    sessionId: id,
    firstPrompt: 'test prompt for $id',
    lastPrompt: lastPrompt,
    created: '2025-01-01T00:00:00Z',
    modified: modified,
    gitBranch: 'main',
    projectPath: projectPath,
    workspace: workspace,
    isSidechain: false,
    searchMatch: searchMatch,
  );
}

SessionInfo _runningSession({
  required String id,
  String projectPath = '/home/user/project-a',
  String? projectId,
  String? projectName,
  String? claudeSessionId,
}) {
  return SessionInfo.fromJson({
    'id': id,
    'claudeSessionId': ?claudeSessionId,
    'projectPath': projectPath,
    'status': 'running',
    'createdAt': '2025-01-01T12:00:00Z',
    'lastActivityAt': '2025-01-01T12:00:00Z',
    'gitBranch': 'main',
    'lastMessage': 'Working on something',
    'messageCount': 1,
    if (projectId != null)
      'workspace': {
        'kind': 'project',
        'projectId': projectId,
        'projectName': projectName,
        'rootPaths': [projectPath],
      },
  });
}

Widget _buildHomeContent({
  List<SessionInfo> sessions = const [],
  List<OfflinePendingAction> offlinePendingActions = const [],
  List<RecentSession> recentSessions = const [],
  List<WorkspaceProject> workspaceProjects = const [],
  Set<String> accumulatedProjectPaths = const {},
  Set<String> pinnedProjectPaths = const {},
  Set<String> pinnedSessionKeys = const {},
  bool prioritizePinnedRunningSessions = false,
  String searchQuery = '',
  RecentSessionFilters filters = const RecentSessionFilters(),
  bool supportsAdvancedFilters = false,
  Set<String> exhaustedProjectPaths = const {},
  Map<String, int> projectSessionDisplayLimits = const {},
  String? currentProjectFilter,
  bool hasMoreSessions = false,
  bool isInitialLoading = false,
  bool showMacOSNativeAppBanner = false,
  List<UsageInfo>? usageOverride,
  VoidCallback? onOpenUsageSettings,
  VoidCallback? onDismissMacOSNativeAppBanner,
  ValueChanged<String?>? onSelectProject,
  ValueChanged<String>? onLoadMoreProject,
  required SessionListCubit cubit,
  required DraftService draftService,
  required RevenueCatService revenueCatService,
  required SupportBannerService supportBannerService,
}) {
  return MultiRepositoryProvider(
    providers: [
      RepositoryProvider<DraftService>.value(value: draftService),
      RepositoryProvider<RevenueCatService>.value(value: revenueCatService),
      RepositoryProvider<SupportBannerService>.value(
        value: supportBannerService,
      ),
    ],
    child: MaterialApp(
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      theme: AppTheme.darkTheme,
      home: Scaffold(
        body: MultiBlocProvider(
          providers: [BlocProvider<SessionListCubit>.value(value: cubit)],
          child: HomeContent(
            connectionState: BridgeConnectionState.connected,
            sessions: sessions,
            offlinePendingActions: offlinePendingActions,
            recentSessions: recentSessions,
            workspaceProjects: workspaceProjects,
            accumulatedProjectPaths: accumulatedProjectPaths,
            pinnedProjectPaths: pinnedProjectPaths,
            pinnedSessionKeys: pinnedSessionKeys,
            prioritizePinnedRunningSessions: prioritizePinnedRunningSessions,
            filters: filters,
            supportsAdvancedFilters: supportsAdvancedFilters,
            exhaustedProjectPaths: exhaustedProjectPaths,
            projectSessionDisplayLimits: projectSessionDisplayLimits,
            searchQuery: searchQuery,
            isLoadingMore: false,
            isInitialLoading: isInitialLoading,
            hasMoreSessions: hasMoreSessions,
            currentProjectFilter: currentProjectFilter,
            onNewSession: () {},
            onTapRunning: (
              id, {
              projectPath,
              workspace,
              gitBranch,
              worktreePath,
              provider,
              permissionMode,
              sandboxMode,
              approvalPolicy,
              approvalsReviewer,
            }) {},
            onStopSession: (_) {},
            onResumeSession: (_) {},
            onLongPressRecentSession: (_, _) {},
            onArchiveSession: (_) {},
            onLongPressRunningSession: (_, _) {},
            onSelectProject: onSelectProject ?? (_) {},
            onLoadMore: () {},
            onLoadMoreProject: onLoadMoreProject ?? (_) {},
            providerFilter: ProviderFilter.all,
            namedOnly: false,
            onToggleProvider: () {},
            onToggleNamed: () {},
            showMacOSNativeAppBanner: showMacOSNativeAppBanner,
            usageOverride: usageOverride,
            onOpenUsageSettings: onOpenUsageSettings,
            onDismissMacOSNativeAppBanner: onDismissMacOSNativeAppBanner,
          ),
        ),
      ),
    ),
  );
}

Future<void> _useGroupedLayout() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('session_list_group_recent_sessions', true);
}

void main() {
  late _MockBridgeService mockBridge;
  late SessionListCubit cubit;
  late DraftService draftService;
  late RevenueCatService revenueCatService;
  late SupportBannerService supportBannerService;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    draftService = DraftService(prefs);
    revenueCatService = RevenueCatService(
      publicApiKey: '',
      platform: TargetPlatform.macOS,
    );
    supportBannerService = SupportBannerService(
      prefs: prefs,
      reviewService: InAppReviewService(
        prefs: prefs,
        appVersionLoader: () async => '1.0.0',
      ),
    );
    mockBridge = _MockBridgeService();
    cubit = SessionListCubit(bridge: mockBridge);
  });

  tearDown(() async {
    cubit.close();
    mockBridge.dispose();
    await revenueCatService.dispose();
  });

  group('HomeContent skeleton', () {
    testWidgets('lists a workspace Project with no loaded recent session', (
      tester,
    ) async {
      String? selectedProject;
      await tester.pumpWidget(
        _buildHomeContent(
          workspaceProjects: const [
            WorkspaceProject(
              id: 'mobile-api',
              name: 'Mobile + API',
              rootPaths: ['/workspace/mobile', '/workspace/api'],
              createdAt: '2026-09-01T00:00:00Z',
              updatedAt: '2026-09-01T00:00:00Z',
            ),
          ],
          onSelectProject: (project) => selectedProject = project,
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('project_filter_chip')));
      await tester.pumpAndSettle();
      expect(find.text('Mobile + API'), findsOneWidget);

      await tester.tap(find.text('Mobile + API'));
      await tester.pumpAndSettle();
      expect(selectedProject, 'project:mobile-api');
    });

    testWidgets('lists both a workspace Project and its primary folder', (
      tester,
    ) async {
      String? selectedProject;
      final assignedSession = RecentSession(
        sessionId: 'assigned-session',
        firstPrompt: 'assigned prompt',
        created: '2025-01-01T00:00:00Z',
        modified: '2025-01-01T00:00:00Z',
        gitBranch: 'main',
        projectPath: '/workspace/.worktrees/feature',
        isSidechain: false,
        workspace: const SessionWorkspaceInfo(
          kind: 'project',
          projectId: 'flutter-apps',
          projectName: 'Flutter apps',
          rootPaths: ['/workspace/flutter-primary', '/workspace/flutter-ui'],
        ),
      );
      await tester.pumpWidget(
        _buildHomeContent(
          recentSessions: [assignedSession],
          accumulatedProjectPaths: const {'/workspace/.worktrees/feature'},
          workspaceProjects: const [
            WorkspaceProject(
              id: 'flutter-apps',
              name: 'Flutter apps',
              rootPaths: [
                '/workspace/flutter-primary',
                '/workspace/flutter-ui',
              ],
              createdAt: '2026-09-01T00:00:00Z',
              updatedAt: '2026-09-01T00:00:00Z',
            ),
          ],
          onSelectProject: (project) => selectedProject = project,
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('project_filter_chip')));
      await tester.pumpAndSettle();
      expect(find.text('Flutter apps'), findsWidgets);
      expect(find.text('flutter-primary'), findsOneWidget);
      expect(find.text('feature'), findsNothing);
      expect(
        tester.getTopLeft(find.text('Flutter apps').first).dy,
        lessThan(tester.getTopLeft(find.text('flutter-primary')).dy),
      );

      await tester.tap(
        find.byKey(const ValueKey('project_option_/workspace/flutter-primary')),
      );
      await tester.pumpAndSettle();
      expect(selectedProject, '/workspace/flutter-primary');

      await tester.tap(find.byKey(const ValueKey('project_filter_chip')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('project_option_project:flutter-apps')),
      );
      await tester.pumpAndSettle();
      expect(selectedProject, 'project:flutter-apps');
    });

    testWidgets(
      'keeps a folder filter when assigned and unassigned sessions share it',
      (tester) async {
        await tester.pumpWidget(
          _buildHomeContent(
            recentSessions: [
              _session(
                id: 'removed-project-session',
                projectPath: '/workspace/shared',
                workspace: const SessionWorkspaceInfo(
                  kind: 'project',
                  projectId: 'removed-project',
                  projectName: 'Removed Project',
                  rootPaths: ['/workspace/shared'],
                ),
              ),
              _session(
                id: 'ordinary-session',
                projectPath: '/workspace/shared',
              ),
            ],
            accumulatedProjectPaths: const {'/workspace/shared'},
            cubit: cubit,
            draftService: draftService,
            revenueCatService: revenueCatService,
            supportBannerService: supportBannerService,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('project_filter_chip')));
        await tester.pumpAndSettle();
        expect(find.text('Removed Project'), findsWidgets);
        expect(
          find.byKey(const ValueKey('project_option_/workspace/shared')),
          findsOneWidget,
        );
      },
    );

    testWidgets('keeps running sessions in the given order unless pinned '
        'priority is on', (tester) async {
      Widget build({required bool prioritize}) => _buildHomeContent(
        sessions: [
          _runningSession(
            id: 'other',
            projectPath: '/workspace/other',
            projectId: 'other',
            projectName: 'Other Project',
          ),
          _runningSession(
            id: 'pinned-project',
            projectPath: '/workspace/pinned',
            projectId: 'pinned',
            projectName: 'Pinned Project',
          ),
          _runningSession(
            id: 'pinned-session',
            projectPath: '/workspace/third',
            projectId: 'third',
            projectName: 'Third Project',
            claudeSessionId: 'provider-session',
          ),
        ],
        pinnedProjectPaths: const {'project:pinned'},
        pinnedSessionKeys: {
          sessionPinKey(
            provider: null,
            projectPath: '/workspace/third',
            sessionId: 'provider-session',
          ),
        },
        prioritizePinnedRunningSessions: prioritize,
        cubit: cubit,
        draftService: draftService,
        revenueCatService: revenueCatService,
        supportBannerService: supportBannerService,
      );
      double top(String id) =>
          tester.getTopLeft(find.byKey(ValueKey('running_session_$id'))).dy;

      await tester.pumpWidget(build(prioritize: false));
      await tester.pump(const Duration(milliseconds: 100));
      expect(top('other'), lessThan(top('pinned-project')));
      expect(top('pinned-project'), lessThan(top('pinned-session')));

      await tester.pumpWidget(build(prioritize: true));
      await tester.pump(const Duration(milliseconds: 100));
      expect(top('pinned-session'), lessThan(top('pinned-project')));
      expect(top('pinned-project'), lessThan(top('other')));
    });

    testWidgets('prioritizes a pinned workspace Project in running sessions '
        'and the project filter', (tester) async {
      await tester.pumpWidget(
        _buildHomeContent(
          sessions: [
            _runningSession(
              id: 'other',
              projectPath: '/workspace/other',
              projectId: 'other',
              projectName: 'Other Project',
            ),
            _runningSession(
              id: 'pinned',
              projectPath: '/workspace/pinned',
              projectId: 'pinned',
              projectName: 'Pinned Project',
            ),
          ],
          workspaceProjects: const [
            WorkspaceProject(
              id: 'other',
              name: 'Other Project',
              rootPaths: ['/workspace/other'],
              createdAt: '2026-09-01T00:00:00Z',
              updatedAt: '2026-09-01T00:00:00Z',
            ),
            WorkspaceProject(
              id: 'pinned',
              name: 'Pinned Project',
              rootPaths: ['/workspace/pinned'],
              createdAt: '2026-09-01T00:00:00Z',
              updatedAt: '2026-09-01T00:00:00Z',
            ),
          ],
          pinnedProjectPaths: const {'project:pinned'},
          prioritizePinnedRunningSessions: true,
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        tester
            .getTopLeft(find.byKey(const ValueKey('running_session_pinned')))
            .dy,
        lessThan(
          tester
              .getTopLeft(find.byKey(const ValueKey('running_session_other')))
              .dy,
        ),
      );

      await tester.tap(find.byKey(const ValueKey('project_filter_chip')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        tester.getTopLeft(find.text('Pinned Project').last).dy,
        lessThan(tester.getTopLeft(find.text('Other Project').last).dy),
      );
    });

    testWidgets('shows SessionListSkeleton when isInitialLoading is true and '
        'no sessions exist', (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          _buildHomeContent(
            recentSessions: const [],
            isInitialLoading: true,
            cubit: cubit,
            draftService: draftService,
            revenueCatService: revenueCatService,
            supportBannerService: supportBannerService,
          ),
        );
        await tester.pump();

        expect(find.byType(SessionListSkeleton), findsOneWidget);
        expect(find.text('Recent Sessions'), findsOneWidget);
        expect(find.text('No active sessions'), findsOneWidget);
        expect(find.text('Loading sessions...'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('session_list_loading_status')),
          findsOneWidget,
        );
        expect(find.bySemanticsLabel('Loading sessions...'), findsOneWidget);
        expect(
          find.bySemanticsLabel(RegExp('Implement the new feature')),
          findsNothing,
        );
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('shows empty state when isInitialLoading is false and '
        'no sessions exist', (tester) async {
      await tester.pumpWidget(
        _buildHomeContent(
          recentSessions: const [],
          isInitialLoading: false,
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pump();

      // Skeletonizer should NOT be present
      expect(find.byType(SessionListSkeleton), findsNothing);
      // Empty state should show the "New Session" button
      expect(find.text('New Session'), findsOneWidget);
      expect(find.text('Running'), findsOneWidget);
      expect(find.text('No active sessions'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('running_sessions_empty_message')),
        findsOneWidget,
      );
    });

    testWidgets('records the header width for the usage settings preview', (
      tester,
    ) async {
      // A narrow sidebar: the preview must shrink the way this pane does.
      tester.view.physicalSize = const Size(260, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      RunningSessionsHeader.lastListWidth = null;

      await tester.pumpWidget(
        _buildHomeContent(
          recentSessions: [_session(id: 's1')],
          usageOverride: const [
            UsageInfo(
              provider: 'codex',
              sevenDay: UsageWindow(utilization: 14, resetsAt: ''),
            ),
          ],
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pump();

      // 260 minus the 12px list padding on each side.
      expect(RunningSessionsHeader.lastListWidth, 236);
    });

    testWidgets('keeps Codex usage visible when no session is active', (
      tester,
    ) async {
      var tapCount = 0;
      await tester.pumpWidget(
        _buildHomeContent(
          recentSessions: [_session(id: 's1')],
          usageOverride: const [
            UsageInfo(
              provider: 'codex',
              sevenDay: UsageWindow(utilization: 14, resetsAt: ''),
            ),
          ],
          onOpenUsageSettings: () => tapCount++,
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pump();

      expect(find.text('Running'), findsOneWidget);
      expect(find.text('No active sessions'), findsOneWidget);
      expect(find.text('Remaining'), findsNothing);
      expect(
        find.byKey(const ValueKey('usage_summary_icon_codex')),
        findsOneWidget,
      );
      expect(find.text('1w 86%', findRichText: true), findsOneWidget);
      expect(
        tester
            .getRect(find.byKey(const ValueKey('usage_summary_button')))
            .height,
        44,
      );

      await tester.tap(find.byKey(const ValueKey('usage_summary_button')));
      expect(tapCount, 1);
    });

    testWidgets('shows Claude and Codex usage on a narrow scaled screen', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(
        _buildHomeContent(
          recentSessions: [_session(id: 's1')],
          usageOverride: const [
            UsageInfo(
              provider: 'codex',
              sevenDay: UsageWindow(utilization: 47, resetsAt: ''),
            ),
            UsageInfo(
              provider: 'claude',
              fiveHour: UsageWindow(utilization: 20, resetsAt: ''),
              sevenDay: UsageWindow(utilization: 60, resetsAt: ''),
            ),
          ],
          onOpenUsageSettings: () {},
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Remaining'), findsNothing);
      expect(
        find.byKey(const ValueKey('usage_summary_icon_claude')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('usage_summary_icon_codex')),
        findsOneWidget,
      );
      final button = tester.getRect(
        find.byKey(const ValueKey('usage_summary_button')),
      );
      expect(button.height, 44);
      final summary = tester.getRect(
        find.byKey(const ValueKey('usage_summary')),
      );
      expect(summary.right, lessThanOrEqualTo(button.right + 0.1));
      expect(summary.bottom, lessThanOrEqualTo(button.bottom + 0.1));
    });

    testWidgets('keeps the 44px usage target with an active session', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildHomeContent(
          sessions: [_runningSession(id: 'r1')],
          recentSessions: [_session(id: 's1')],
          usageOverride: const [
            UsageInfo(
              provider: 'codex',
              sevenDay: UsageWindow(utilization: 14, resetsAt: ''),
            ),
          ],
          onOpenUsageSettings: () {},
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pump();

      expect(
        tester
            .getRect(find.byKey(const ValueKey('usage_summary_button')))
            .height,
        44,
      );
      final icon = tester.widget<Icon>(
        find.byKey(const ValueKey('running_sessions_header_icon')),
      );
      expect(icon.icon, Icons.play_arrow_rounded);
      expect(icon.shadows, isNotEmpty);

      final labelCenterY = tester
          .getCenter(
            find.byKey(const ValueKey('running_sessions_header_label')),
          )
          .dy;
      final usageCenterY = tester
          .getCenter(find.byKey(const ValueKey('usage_summary')))
          .dy;
      expect((labelCenterY - usageCenterY).abs(), lessThanOrEqualTo(1.5));
    });

    testWidgets('shows real session cards (not skeleton) when sessions exist '
        'and isInitialLoading is false', (tester) async {
      await tester.pumpWidget(
        _buildHomeContent(
          recentSessions: [
            _session(id: 's1'),
            _session(id: 's2'),
          ],
          isInitialLoading: false,
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pump();

      // No skeleton
      expect(find.byType(SessionListSkeleton), findsNothing);
      // Real session cards should be visible
      expect(find.text('test prompt for s1'), findsOneWidget);
      expect(find.text('test prompt for s2'), findsOneWidget);
    });

    testWidgets('hides a project after its recent sessions are exhausted', (
      tester,
    ) async {
      await _useGroupedLayout();
      const emptyProject = '/home/user/empty-project';
      const activeProject = '/home/user/active-project';
      await tester.pumpWidget(
        _buildHomeContent(
          recentSessions: [_session(id: 's1', projectPath: activeProject)],
          accumulatedProjectPaths: const {emptyProject, activeProject},
          exhaustedProjectPaths: const {emptyProject, activeProject},
          isInitialLoading: false,
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pump();

      expect(
        find.byKey(const ValueKey('project_header_$emptyProject')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('project_header_$activeProject')),
        findsOneWidget,
      );
    });

    testWidgets('hides an unloaded project until it has a session', (
      tester,
    ) async {
      const unloadedProject = '/home/user/unloaded-project';
      await tester.pumpWidget(
        _buildHomeContent(
          accumulatedProjectPaths: const {unloadedProject},
          isInitialLoading: false,
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pump();

      expect(
        find.byKey(const ValueKey('project_header_$unloadedProject')),
        findsNothing,
      );
    });

    testWidgets(
      'keeps global pagination when empty project headers are hidden',
      (tester) async {
        const unloadedProject = '/home/user/unloaded-project';
        await tester.pumpWidget(
          _buildHomeContent(
            accumulatedProjectPaths: const {unloadedProject},
            hasMoreSessions: true,
            isInitialLoading: false,
            cubit: cubit,
            draftService: draftService,
            revenueCatService: revenueCatService,
            supportBannerService: supportBannerService,
          ),
        );
        await tester.pump();

        expect(
          find.byKey(const ValueKey('project_header_$unloadedProject')),
          findsNothing,
        );
        expect(find.byKey(const ValueKey('load_more_button')), findsOneWidget);
      },
    );

    testWidgets('shows only five sessions per project by default', (
      tester,
    ) async {
      await _useGroupedLayout();
      await tester.pumpWidget(
        _buildHomeContent(
          recentSessions: [for (var i = 1; i <= 6; i++) _session(id: 's$i')],
          isInitialLoading: false,
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pump();

      expect(find.text('test prompt for s1'), findsOneWidget);
      expect(find.text('test prompt for s5'), findsOneWidget);
      expect(find.text('test prompt for s6'), findsNothing);
      expect(
        find.byKey(const ValueKey('project_show_more_/home/user/project-a')),
        findsOneWidget,
      );
    });

    testWidgets('uses current Project name and stable id for grouped paging', (
      tester,
    ) async {
      await _useGroupedLayout();
      String? requestedProject;
      const workspace = SessionWorkspaceInfo(
        kind: 'project',
        projectId: 'flutter-apps',
        projectName: 'Old Project name',
        rootPaths: ['/workspace/ccpocket', '/workspace/api'],
      );
      await tester.pumpWidget(
        _buildHomeContent(
          recentSessions: [
            for (var i = 1; i <= 6; i++)
              _session(
                id: 'custom-$i',
                projectPath: '/workspace/ccpocket',
                workspace: workspace,
              ),
          ],
          workspaceProjects: const [
            WorkspaceProject(
              id: 'flutter-apps',
              name: 'Flutter apps',
              rootPaths: ['/workspace/ccpocket', '/workspace/api'],
              createdAt: '',
              updatedAt: '',
            ),
          ],
          onLoadMoreProject: (value) => requestedProject = value,
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pump();

      expect(find.text('Old Project name'), findsNothing);
      expect(find.text('Flutter apps'), findsWidgets);
      await tester.tap(find.byKey(const ValueKey('project_filter_chip')));
      await tester.pumpAndSettle();
      expect(find.text('Old Project name'), findsNothing);
      expect(find.text('Flutter apps'), findsWidgets);
      final showMore = find.byKey(
        const ValueKey('project_show_more_project:flutter-apps'),
      );
      expect(showMore, findsOneWidget);
      tester.widget<InkWell>(showMore).onTap!();
      expect(requestedProject, 'project:flutter-apps');
    });

    testWidgets(
      'shows expanded project sessions after display limit increases',
      (tester) async {
        await _useGroupedLayout();
        await tester.pumpWidget(
          _buildHomeContent(
            recentSessions: [for (var i = 1; i <= 6; i++) _session(id: 's$i')],
            exhaustedProjectPaths: const {'/home/user/project-a'},
            projectSessionDisplayLimits: const {'/home/user/project-a': 25},
            isInitialLoading: false,
            cubit: cubit,
            draftService: draftService,
            revenueCatService: revenueCatService,
            supportBannerService: supportBannerService,
          ),
        );
        await tester.pump();

        expect(find.text('test prompt for s6'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('project_show_more_/home/user/project-a')),
          findsNothing,
        );
      },
    );

    testWidgets('ungrouped toggle reveals loaded sessions and persists', (
      tester,
    ) async {
      await _useGroupedLayout();
      await tester.pumpWidget(
        _buildHomeContent(
          recentSessions: [for (var i = 1; i <= 6; i++) _session(id: 's$i')],
          exhaustedProjectPaths: const {'/home/user/project-a'},
          isInitialLoading: false,
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pump();

      expect(find.text('test prompt for s6'), findsNothing);
      expect(
        find.byKey(const ValueKey('project_show_more_/home/user/project-a')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey('recent_display_settings_button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('recent_layout_list')));
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.byType(SegmentedButton<bool>))).pop();
      await tester.pumpAndSettle();

      expect(
        find.text('test prompt for s6', skipOffstage: false),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('project_show_more_/home/user/project-a')),
        findsNothing,
      );

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('session_list_group_recent_sessions'), isFalse);
    });

    testWidgets('ungrouped mode uses global load more pagination', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildHomeContent(
          recentSessions: [_session(id: 's1')],
          hasMoreSessions: true,
          isInitialLoading: false,
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pump();

      await tester.tap(
        find.byKey(const ValueKey('recent_display_settings_button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('recent_layout_list')));
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.byType(SegmentedButton<bool>))).pop();
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('project_show_more_/home/user/project-a')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('load_more_button')), findsOneWidget);
    });

    testWidgets('hides project Show more when project is exhausted', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildHomeContent(
          recentSessions: [_session(id: 's1')],
          exhaustedProjectPaths: const {'/home/user/project-a'},
          isInitialLoading: false,
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pump();

      expect(
        find.byKey(const ValueKey('project_show_more_/home/user/project-a')),
        findsNothing,
      );
    });

    testWidgets(
      'uses global load more instead of project Show more in filter',
      (tester) async {
        await tester.pumpWidget(
          _buildHomeContent(
            recentSessions: [_session(id: 's1')],
            currentProjectFilter: '/home/user/project-a',
            hasMoreSessions: true,
            isInitialLoading: false,
            cubit: cubit,
            draftService: draftService,
            revenueCatService: revenueCatService,
            supportBannerService: supportBannerService,
          ),
        );
        await tester.pump();

        expect(
          find.byKey(const ValueKey('project_show_more_/home/user/project-a')),
          findsNothing,
        );
        expect(find.byKey(const ValueKey('load_more_button')), findsOneWidget);
      },
    );

    testWidgets('shows skeleton below running sessions when '
        'isInitialLoading is true', (tester) async {
      await tester.pumpWidget(
        _buildHomeContent(
          sessions: [_runningSession(id: 'r1')],
          recentSessions: const [],
          isInitialLoading: true,
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pump();

      // Running session section should be visible
      expect(find.text('Running'), findsAtLeast(1));
      // Skeleton should show for recent sessions section
      expect(find.byType(SessionListSkeleton), findsOneWidget);
      expect(find.text('Recent Sessions'), findsOneWidget);
    });

    testWidgets('shows real recent sessions (not skeleton) below running '
        'sessions when loaded', (tester) async {
      await tester.pumpWidget(
        _buildHomeContent(
          sessions: [_runningSession(id: 'r1')],
          recentSessions: [_session(id: 's1')],
          isInitialLoading: false,
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pump();

      // Running section visible
      expect(find.text('Running'), findsAtLeast(1));
      // No skeleton
      expect(find.byType(SessionListSkeleton), findsNothing);
      // Real recent session visible
      expect(find.text('test prompt for s1'), findsOneWidget);
    });

    testWidgets(
      'shows pending resume under Running and hides matching Recent',
      (tester) async {
        await tester.pumpWidget(
          _buildHomeContent(
            offlinePendingActions: [
              OfflinePendingAction(
                id: 'pending-resume-s1',
                kind: OfflinePendingActionKind.resume,
                projectPath: '/home/user/project-a',
                provider: 'claude',
                sessionId: 's1',
                createdAt: DateTime.utc(2026, 1, 1),
              ),
            ],
            recentSessions: [
              _session(id: 's1'),
              _session(id: 's2'),
            ],
            isInitialLoading: false,
            cubit: cubit,
            draftService: draftService,
            revenueCatService: revenueCatService,
            supportBannerService: supportBannerService,
          ),
        );
        await tester.pump();

        expect(find.text('Running'), findsOneWidget);
        expect(find.text('Resume pending'), findsOneWidget);
        expect(find.text('test prompt for s1'), findsNothing);
        expect(find.text('test prompt for s2'), findsOneWidget);
      },
    );

    testWidgets('labels an accepted resume as restoring', (tester) async {
      await tester.pumpWidget(
        _buildHomeContent(
          offlinePendingActions: [
            OfflinePendingAction(
              id: 'processing-resume-s1',
              kind: OfflinePendingActionKind.resume,
              state: OfflinePendingActionState.processing,
              canCancel: false,
              projectPath: '/home/user/project-a',
              provider: 'codex',
              sessionId: 's1',
              createdAt: DateTime.utc(2026, 1, 1),
            ),
          ],
          recentSessions: [_session(id: 's1')],
          isInitialLoading: false,
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pump();

      expect(find.text('Restoring'), findsOneWidget);
      expect(
        find.text('Sessions with many images may take longer'),
        findsOneWidget,
      );
      expect(find.text('Loading session history'), findsOneWidget);
      expect(find.text('Processing on your Mac or PC'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('pending_session_cancel_button')),
        findsNothing,
      );
    });

    testWidgets('shows skeleton while loading even if recent sessions exist', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildHomeContent(
          recentSessions: [_session(id: 's1')],
          isInitialLoading: true,
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pump();

      // While loading, skeleton should be preferred over stale cards.
      expect(find.byType(SessionListSkeleton), findsOneWidget);
      expect(find.text('test prompt for s1'), findsNothing);
    });

    testWidgets('shows macOS native app banner when requested', (tester) async {
      await tester.pumpWidget(
        _buildHomeContent(
          recentSessions: [_session(id: 's1')],
          showMacOSNativeAppBanner: true,
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pump();

      expect(
        find.byKey(const ValueKey('macos_native_app_banner')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('macos_native_app_banner_open_button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('macos_native_app_banner_dismiss_button')),
        findsOneWidget,
      );
    });

    testWidgets('calls dismiss callback from macOS native app banner', (
      tester,
    ) async {
      var dismissed = false;
      await tester.pumpWidget(
        _buildHomeContent(
          recentSessions: [_session(id: 's1')],
          showMacOSNativeAppBanner: true,
          onDismissMacOSNativeAppBanner: () => dismissed = true,
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pump();

      await tester.tap(
        find.byKey(const ValueKey('macos_native_app_banner_dismiss_button')),
      );

      expect(dismissed, isTrue);
    });
  });

  group('HomeContent recent filters', () {
    Future<void> useListLayout() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('session_list_group_recent_sessions', false);
    }

    testWidgets('list mode shows pinned sessions first even when the pin '
        'was stored with another project path', (tester) async {
      await useListLayout();
      final now = DateTime.now().toUtc();
      await tester.pumpWidget(
        _buildHomeContent(
          recentSessions: [
            _session(id: 'recent', modified: now.toIso8601String()),
            _session(
              id: 'old-pinned',
              projectPath: '/repo',
              modified: '2024-01-01T00:00:00Z',
            ),
          ],
          pinnedSessionKeys: {
            sessionPinKey(
              provider: 'claude',
              projectPath: '/repo/.worktrees/feature',
              sessionId: 'old-pinned',
            ),
          },
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('recent_pinned_section')), findsOne);
      expect(
        tester.getTopLeft(find.text('test prompt for old-pinned')).dy,
        lessThan(tester.getTopLeft(find.text('test prompt for recent')).dy),
      );
      // The unpinned session sits under a "Today" date header.
      expect(find.text('Today'), findsOneWidget);
    });

    testWidgets('list mode shows only the time under a date header and '
        'keeps the date on pinned cards', (tester) async {
      await useListLayout();
      // Local times in a past year, so the date label is always y/M/d.
      final dated = DateTime(2020, 3, 4, 9, 5);
      final pinned = DateTime(2020, 5, 6, 7, 8);
      await tester.pumpWidget(
        _buildHomeContent(
          recentSessions: [
            _session(id: 'pinned', modified: pinned.toIso8601String()),
            _session(id: 'dated', modified: dated.toIso8601String()),
          ],
          pinnedSessionKeys: {
            sessionPinKey(
              provider: 'claude',
              projectPath: '/repo',
              sessionId: 'pinned',
            ),
          },
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('recent_date_header_2020-3-4')),
        findsOne,
      );
      expect(find.text('09:05'), findsOneWidget);
      expect(find.text('2020/3/4'), findsNothing);
      expect(find.text('2020/5/6'), findsOneWidget);
      expect(find.text('07:08'), findsNothing);
    });

    testWidgets('list mode keeps load more on an empty page that has more', (
      tester,
    ) async {
      await useListLayout();
      await tester.pumpWidget(
        _buildHomeContent(
          recentSessions: const [],
          accumulatedProjectPaths: const {'/w/a'},
          searchQuery: 'needle',
          hasMoreSessions: true,
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No sessions match the current filters'), findsOne);
      expect(find.byKey(const ValueKey('load_more_button')), findsOneWidget);
    });

    testWidgets('keeps an empty favorite project group in grouped mode', (
      tester,
    ) async {
      await _useGroupedLayout();
      String? requested;
      await tester.pumpWidget(
        _buildHomeContent(
          recentSessions: [_session(id: 's1')],
          workspaceProjects: const [
            WorkspaceProject(
              id: 'fav',
              name: 'Favorite Project',
              rootPaths: ['/workspace/fav'],
              createdAt: '2026-09-01T00:00:00Z',
              updatedAt: '2026-09-01T00:00:00Z',
            ),
          ],
          pinnedProjectPaths: const {'project:fav'},
          onLoadMoreProject: (value) => requested = value,
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pumpAndSettle();

      final showMore = find.byKey(
        const ValueKey('project_show_more_project:fav'),
      );
      expect(showMore, findsOneWidget);
      expect(
        tester.getTopLeft(showMore).dy,
        lessThan(tester.getTopLeft(find.text('test prompt for s1')).dy),
      );
      tester.widget<InkWell>(showMore).onTap!();
      expect(requested, 'project:fav');
    });

    testWidgets('shows where a search matched and highlights the query', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildHomeContent(
          recentSessions: [
            _session(
              id: 'hit',
              searchMatch: const RecentSessionSearchMatch(
                field: RecentSessionSearchField.content,
                snippet: 'fixed the needle crash',
              ),
            ),
          ],
          searchQuery: 'needle',
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('recent_session_match_hit')),
        findsOneWidget,
      );
      expect(
        find.textContaining('Matched: Conversation', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('project, AI tool, period and pinned come in that order with '
        'short labels; search and display settings live in the header', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1600, 2400);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _buildHomeContent(
          recentSessions: [_session(id: 's1')],
          supportsAdvancedFilters: true,
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pumpAndSettle();

      double x(String key) => tester.getTopLeft(find.byKey(ValueKey(key))).dx;
      expect(x('project_filter_chip'), lessThan(x('provider_filter_chip')));
      expect(x('provider_filter_chip'), lessThan(x('period_filter_chip')));
      expect(x('period_filter_chip'), lessThan(x('recent_pinned_only_chip')));
      expect(find.text('Project'), findsOneWidget);
      expect(find.text('AI tool'), findsOneWidget);
      expect(find.text('Period'), findsOneWidget);
      // No inline search field and no advanced chip without conditions.
      expect(find.byKey(const ValueKey('search_field')), findsNothing);
      expect(find.byKey(const ValueKey('advanced_search_chip')), findsNothing);
      expect(
        find.byKey(const ValueKey('recent_grouping_toggle')),
        findsNothing,
      );

      await tester.tap(find.byKey(const ValueKey('search_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('advanced_search_query')), findsOne);
    });

    testWidgets('shows the advanced chip while a keyword is set', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildHomeContent(
          recentSessions: [_session(id: 's1')],
          searchQuery: 'needle',
          supportsAdvancedFilters: true,
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('advanced_search_chip')),
        100,
        scrollable: find
            .descendant(
              of: find.byType(SessionFilterBar),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('Advanced 1'), findsOneWidget);
    });

    testWidgets('project picker supports multi-select with favorites', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _buildHomeContent(
          recentSessions: [_session(id: 's1')],
          accumulatedProjectPaths: const {'/w/a', '/w/b', '/w/c'},
          pinnedProjectPaths: const {'/w/a', '/w/b'},
          supportsAdvancedFilters: true,
          cubit: cubit,
          draftService: draftService,
          revenueCatService: revenueCatService,
          supportBannerService: supportBannerService,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('project_filter_chip')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('project_picker_select_favorites')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('project_picker_apply')));
      await tester.pumpAndSettle();

      expect(cubit.state.filters.projectKeys, {'/w/a', '/w/b'});
    });

    testWidgets(
      'hides advanced and clear chips when searchContent/dateField are inactive',
      (tester) async {
        tester.view.physicalSize = const Size(1600, 2400);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          _buildHomeContent(
            recentSessions: [_session(id: 's1')],
            supportsAdvancedFilters: true,
            filters: const RecentSessionFilters(
              dateField: RecentDateField.created,
              searchContent: true,
            ),
            cubit: cubit,
            draftService: draftService,
            revenueCatService: revenueCatService,
            supportBannerService: supportBannerService,
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('advanced_search_chip')),
          findsNothing,
        );
        expect(find.byKey(const ValueKey('clear_filters_chip')), findsNothing);

        // Once paired with a keyword and period, both count toward Advanced.
        await tester.pumpWidget(
          _buildHomeContent(
            recentSessions: [_session(id: 's1')],
            searchQuery: 'needle',
            supportsAdvancedFilters: true,
            filters: const RecentSessionFilters(
              dateFilter: RecentDateFilter(RecentDatePreset.today),
              dateField: RecentDateField.created,
              searchContent: true,
            ),
            cubit: cubit,
            draftService: draftService,
            revenueCatService: revenueCatService,
            supportBannerService: supportBannerService,
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('advanced_search_chip')),
          findsOneWidget,
        );
        // keyword + searchContent + created dateField = 3
        expect(find.text('Advanced 3'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('clear_filters_chip')),
          findsOneWidget,
        );
      },
    );
  });
}
