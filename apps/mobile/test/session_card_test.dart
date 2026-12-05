import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ccpocket/l10n/app_localizations.dart';
import 'package:ccpocket/l10n/app_localizations_delegates.dart';
import 'package:ccpocket/models/messages.dart';
import 'package:ccpocket/theme/app_theme.dart';
import 'package:ccpocket/theme/provider_style.dart';
import 'package:ccpocket/widgets/session_card.dart';
import 'package:ccpocket/widgets/session_card/settings_summary.dart';
import 'package:ccpocket/widgets/session_card/status_accent.dart';
import 'package:ccpocket/widgets/session_visual_status.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    theme: AppTheme.darkTheme,
    home: Scaffold(body: child),
  );
}

void main() {
  for (final recent in [false, true]) {
    testWidgets('Fast indicator follows tier updates (recent: $recent)', (
      tester,
    ) async {
      for (final tier in [
        'standard',
        'fast',
        'priority',
        'standard',
        null,
        'flex',
      ]) {
        final json = <String, dynamic>{
          'id': 'speed-session',
          'sessionId': 'speed-session',
          'provider': 'codex',
          'projectPath': '/tmp/project',
          'status': 'running',
          'firstPrompt': 'Speed test',
          'createdAt': DateTime.now().toIso8601String(),
          'lastActivityAt': DateTime.now().toIso8601String(),
          'created': DateTime.now().toIso8601String(),
          'modified': DateTime.now().toIso8601String(),
          'gitBranch': 'main',
          'isSidechain': false,
          'codexSettings': {'model': 'gpt-5.4', 'serviceTier': tier},
        };
        await tester.pumpWidget(
          _wrap(
            recent
                ? RecentSessionCard(
                    session: RecentSession.fromJson(json),
                    onTap: () {},
                  )
                : RunningSessionCard(
                    session: SessionInfo.fromJson(json),
                    onTap: () {},
                  ),
          ),
        );
        final indicator = find.byKey(
          const ValueKey('codex_fast_mode_indicator'),
        );
        if (tier == 'fast' || tier == 'priority') {
          expect(indicator, findsOneWidget);
          final icon = tester.widget<Icon>(indicator);
          expect(icon.icon, Icons.bolt);
          expect(icon.color, AppTheme.darkTheme.colorScheme.primary);
          expect(icon.semanticLabel, 'Fast mode on');
        } else {
          expect(indicator, findsNothing);
        }
      }
    });
  }

  testWidgets('recent card shows the date unless timeOnly is set', (
    tester,
  ) async {
    // Local time in a past year, so the default label is always y/M/d.
    final modified = DateTime(2020, 3, 4, 9, 5);
    final session = RecentSession.fromJson({
      'sessionId': 'old-session',
      'provider': 'claude',
      'projectPath': '/tmp/project',
      'firstPrompt': 'Old session',
      'created': modified.toIso8601String(),
      'modified': modified.toIso8601String(),
      'gitBranch': 'main',
      'isSidechain': false,
    });

    await tester.pumpWidget(
      _wrap(RecentSessionCard(session: session, onTap: () {})),
    );
    expect(find.text('2020/3/4'), findsOneWidget);
    expect(find.text('09:05'), findsNothing);

    await tester.pumpWidget(
      _wrap(RecentSessionCard(session: session, timeOnly: true, onTap: () {})),
    );
    expect(find.text('09:05'), findsOneWidget);
    expect(find.text('2020/3/4'), findsNothing);
  });

  group('SessionInfo.fromJson', () {
    test('parses gitBranch, lastMessage', () {
      final json = {
        'id': 'abc123',
        'projectPath': '/home/user/my-app',
        'status': 'running',
        'createdAt': '2025-01-01T00:00:00Z',
        'lastActivityAt': '2025-01-01T01:00:00Z',
        'gitBranch': 'feat/login',
        'lastMessage': 'Fixed the auth bug',
      };
      final info = SessionInfo.fromJson(json);
      expect(info.gitBranch, 'feat/login');
      expect(info.lastMessage, 'Fixed the auth bug');
    });

    test('defaults new fields when missing', () {
      final json = {
        'id': 'abc123',
        'projectPath': '/home/user/my-app',
        'status': 'idle',
        'createdAt': '',
        'lastActivityAt': '',
      };
      final info = SessionInfo.fromJson(json);
      expect(info.gitBranch, '');
      expect(info.lastMessage, '');
    });

    test('parses codex settings from codexSettings object', () {
      final json = {
        'id': 'codex1',
        'provider': 'codex',
        'projectPath': '/home/user/my-app',
        'status': 'idle',
        'createdAt': '',
        'lastActivityAt': '',
        'codexSettings': {
          'approvalPolicy': 'on-request',
          'sandboxMode': 'workspace-write',
          'model': 'gpt-5.3-codex',
        },
      };
      final info = SessionInfo.fromJson(json);
      expect(info.codexApprovalPolicy, 'on-request');
      expect(info.codexSandboxMode, 'workspace-write');
      expect(info.codexModel, 'gpt-5.3-codex');
    });

    test('parses agent metadata', () {
      final json = {
        'id': 'codex-agent',
        'provider': 'codex',
        'projectPath': '/home/user/my-app',
        'status': 'running',
        'createdAt': '',
        'lastActivityAt': '',
        'agentNickname': 'Atlas',
        'agentRole': 'explorer',
      };
      final info = SessionInfo.fromJson(json);
      expect(info.agentNickname, 'Atlas');
      expect(info.agentRole, 'explorer');
    });

    test('parses running session workspace identity', () {
      final info = SessionInfo.fromJson({
        'id': 'workspace-session',
        'provider': 'codex',
        'projectPath': '/workspace/primary',
        'status': 'running',
        'workspace': {
          'kind': 'project',
          'projectId': 'project-1',
          'projectName': 'App and API',
          'rootPaths': ['/workspace/primary', '/workspace/api'],
        },
      });

      expect(info.projectName, 'App and API');
      expect(info.workspaceGroupKey, 'project:project-1');
      expect(info.workspaceRootPaths, ['/workspace/primary', '/workspace/api']);
    });

    test(
      'keeps canonical codex execution mode when legacy permission differs',
      () {
        final json = {
          'id': 'codex-canonical',
          'provider': 'codex',
          'projectPath': '/home/user/my-app',
          'status': 'idle',
          'createdAt': '',
          'lastActivityAt': '',
          'permissionMode': 'acceptEdits',
          'executionMode': 'default',
          'planMode': false,
          'codexSettings': {
            'approvalPolicy': 'on-request',
            'sandboxMode': 'workspace-write',
          },
        };

        final info = SessionInfo.fromJson(json);
        expect(info.resolvedExecutionMode, ExecutionMode.defaultMode);
        expect(info.resolvedPlanMode, isFalse);
      },
    );
  });

  group('RunningSessionCard', () {
    testWidgets('shows the Sozoro Project name while running', (tester) async {
      final session = SessionInfo(
        id: 'workspace-session',
        provider: 'codex',
        projectPath: '/workspace/primary',
        status: 'running',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
        workspace: const SessionWorkspaceInfo(
          kind: 'project',
          projectId: 'project-1',
          projectName: 'App and API',
          rootPaths: ['/workspace/primary', '/workspace/api'],
        ),
      );

      await tester.pumpWidget(
        _wrap(RunningSessionCard(session: session, onTap: () {})),
      );

      expect(find.text('App and API'), findsOneWidget);
      expect(find.text('primary'), findsNothing);
    });

    testWidgets('always shows an empty pin button and calls toggle', (
      tester,
    ) async {
      final session = SessionInfo(
        id: 'pinned-running',
        projectPath: '/home/user/my-app',
        status: 'idle',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
      );
      var toggles = 0;
      var opens = 0;

      await tester.pumpWidget(
        _wrap(
          RunningSessionCard(
            session: session,
            onTap: () => opens++,
            onTogglePinned: () => toggles++,
          ),
        ),
      );

      final pinButton = find.byKey(
        const ValueKey('running_session_pin_pinned-running_button'),
      );
      expect(pinButton, findsOneWidget);
      expect(tester.getSize(pinButton), const Size(28, 18));
      expect(
        find.descendant(
          of: pinButton,
          matching: find.byIcon(Icons.push_pin_outlined),
        ),
        findsOneWidget,
      );
      await tester.tap(pinButton);
      expect(toggles, 1);
      expect(opens, 0);
    });

    testWidgets('shows a filled pin button when pinned', (tester) async {
      final session = SessionInfo(
        id: 'filled-running',
        projectPath: '/home/user/my-app',
        status: 'idle',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
      );

      await tester.pumpWidget(
        _wrap(
          RunningSessionCard(session: session, isPinned: true, onTap: () {}),
        ),
      );

      final pinButton = find.byKey(
        const ValueKey('running_session_pin_filled-running_button'),
      );
      expect(
        find.descendant(of: pinButton, matching: find.byIcon(Icons.push_pin)),
        findsOneWidget,
      );
    });

    testWidgets('keeps the pin at the right edge while waiting approval', (
      tester,
    ) async {
      final session = SessionInfo(
        id: 'approval-pin-alignment',
        provider: 'codex',
        projectPath: '/home/user/my-app',
        status: 'waiting_approval',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
        pendingPermission: const PermissionRequestMessage(
          toolUseId: 'approval-pin-tool',
          toolName: 'Bash',
          input: {'command': 'flutter test'},
        ),
      );

      await tester.pumpWidget(
        _wrap(RunningSessionCard(session: session, onTap: () {})),
      );

      final cardRect = tester.getRect(find.byType(Card));
      final pinRect = tester.getRect(
        find.byKey(
          const ValueKey('running_session_pin_approval-pin-alignment_button'),
        ),
      );

      expect(cardRect.right - pinRect.right, 10);
    });

    testWidgets('extends pin and stop taps to the header edges', (
      tester,
    ) async {
      final session = SessionInfo(
        id: 'hit-area',
        projectPath: '/home/user/my-app',
        status: 'running',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
      );
      var toggles = 0;
      var stops = 0;
      var opens = 0;

      await tester.pumpWidget(
        _wrap(
          RunningSessionCard(
            session: session,
            onTap: () => opens++,
            onStop: () => stops++,
            onTogglePinned: () => toggles++,
          ),
        ),
      );

      final cardRect = tester.getRect(find.byType(Card));
      final pinRect = tester.getRect(
        find.byKey(const ValueKey('running_session_pin_hit-area_button')),
      );
      final stopRect = tester.getRect(
        find.byKey(const ValueKey('running_session_stop_button')),
      );
      // The visible buttons keep their size and spacing.
      expect(pinRect.size, const Size(28, 18));
      expect(stopRect.left - pinRect.right, 6);
      expect(cardRect.right - stopRect.right, 10);

      final pinHit = tester.getRect(
        find.byKey(const ValueKey('running_session_pin_hit-area_hit')),
      );
      final stopHit = tester.getRect(
        find.byKey(const ValueKey('running_session_stop_hit')),
      );
      // The card has a 3px vertical margin outside its surface.
      expect(pinHit.top, cardRect.top + 3);
      expect(stopHit.right, cardRect.right);
      expect(pinHit.right, stopHit.left);
      expect(pinHit.bottom, stopHit.bottom);

      // Taps just outside the visible buttons and at the header edges.
      await tester.tapAt(pinRect.topLeft + const Offset(-4, -4));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tapAt(pinRect.bottomRight + const Offset(2, 2));
      await tester.pump(const Duration(milliseconds: 500));
      expect(toggles, 2);
      // The card clips its rounded corner, so probe the right and top edges
      // instead of the exact corner.
      await tester.tapAt(Offset(stopHit.right - 2, stopHit.center.dy));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tapAt(Offset(stopHit.center.dx, stopHit.top + 2));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tapAt(stopRect.bottomLeft + const Offset(-2, 1));
      expect(stops, 3);
      expect(opens, 0);
    });

    test('maps visual status for running plan session', () {
      final visual = sessionVisualStatusFor(
        rawStatus: 'running',
        permissionMode: PermissionMode.plan.value,
      );

      expect(visual.label, 'Working');
      expect(visual.showPlanBadge, isTrue);
      expect(visual.detail, isNull);
    });

    test('maps visual status for plan approval', () {
      final visual = sessionVisualStatusFor(
        rawStatus: 'waiting_approval',
        permissionMode: PermissionMode.plan.value,
        pendingPermission: const PermissionRequestMessage(
          toolUseId: 'tool-plan',
          toolName: 'ExitPlanMode',
          input: {'plan': 'Test plan'},
        ),
      );

      expect(visual.label, 'Needs You');
      expect(visual.detail, 'Review plan');
      expect(visual.showPlanBadge, isTrue);
    });

    testWidgets(
      'omits gitBranch text and renders unnamed lastMessage on 1 line',
      (tester) async {
        final session = SessionInfo(
          id: 'test-id',
          projectPath: '/home/user/my-app',
          status: 'running',
          createdAt: DateTime.now().toIso8601String(),
          lastActivityAt: DateTime.now().toIso8601String(),
          gitBranch: 'feat/auth',
          lastMessage: 'Implemented login flow',
        );

        await tester.pumpWidget(
          _wrap(
            RunningSessionCard(
              session: session,
              onTap: () {},
              onApproveAlways: (_) {},
            ),
          ),
        );

        // Branch names are omitted from session cards.
        expect(find.text('feat/auth'), findsNothing);
        expect(find.byIcon(Icons.fork_right), findsNothing);
        // Last message is shown on a single header line when unnamed.
        final messageText = tester.widget<Text>(
          find.text('Implemented login flow'),
        );
        expect(messageText.maxLines, 1);
      },
    );

    testWidgets('hides info row when gitBranch empty', (tester) async {
      final session = SessionInfo(
        id: 'test-id',
        projectPath: '/home/user/my-app',
        status: 'idle',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
      );

      await tester.pumpWidget(
        _wrap(
          RunningSessionCard(
            session: session,
            onTap: () {},
            onApproveAlways: (_) {},
          ),
        ),
      );

      // No fork icon when gitBranch is empty
      expect(find.byIcon(Icons.fork_right), findsNothing);
    });

    testWidgets('shows status bar with Working label', (tester) async {
      final session = SessionInfo(
        id: 'test-id',
        projectPath: '/home/user/my-app',
        status: 'running',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
      );

      await tester.pumpWidget(
        _wrap(
          RunningSessionCard(
            session: session,
            onTap: () {},
            onApproveAlways: (_) {},
          ),
        ),
      );

      // Status conveyed by dot tooltip; unnamed header shows muted placeholder
      expect(find.byTooltip('Working'), findsOneWidget);
      expect(find.text('Working'), findsNothing);
      expect(find.text('No Name'), findsOneWidget);
      // Project name as badge
      expect(find.text('my-app'), findsOneWidget);
      // Stop button removed (swipe-to-stop only)
      expect(find.byIcon(Icons.stop_circle_outlined), findsNothing);
    });

    SessionInfo backgroundSession({
      required String provider,
      String status = 'idle',
      int tasks = 0,
      int agents = 0,
    }) => SessionInfo(
      id: 'bg-$provider-$status',
      provider: provider,
      projectPath: '/home/user/my-app',
      status: status,
      createdAt: DateTime.now().toIso8601String(),
      lastActivityAt: DateTime.now().toIso8601String(),
      backgroundTaskCount: tasks,
      backgroundAgentCount: agents,
    );

    testWidgets('shows an idle Claude session as Ready with an agent count', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          RunningSessionCard(
            session: backgroundSession(provider: 'claude', tasks: 2, agents: 2),
            onTap: () {},
          ),
        ),
      );

      expect(find.byTooltip('Ready'), findsOneWidget);
      expect(find.byTooltip('Working'), findsNothing);
      expect(find.text('Working'), findsNothing);
      final agents = find.byKey(const ValueKey('session_card_subagent_badge'));
      final running = Theme.of(tester.element(agents))
          .extension<AppColors>()!
          .statusRunning;
      expect(
        tester
            .widget<Icon>(
              find.descendant(
                of: agents,
                matching: find.byIcon(Icons.hub_outlined),
              ),
            )
            .color,
        running,
      );
      expect(
        find.descendant(of: agents, matching: find.text('2')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: agents, matching: find.byIcon(Icons.hub_outlined)),
        findsOneWidget,
      );
      expect(find.byTooltip('2 agents'), findsOneWidget);
      expect(find.text('2 agents'), findsNothing);
      expect(
        find.byKey(const ValueKey('session_card_background_badge')),
        findsNothing,
      );
    });

    testWidgets(
      'shows Antigravity swarm agent count badge like Claude subagents',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            RunningSessionCard(
              session: backgroundSession(
                provider: 'antigravity',
                status: 'running',
                tasks: 3,
                agents: 3,
              ),
              onTap: () {},
            ),
          ),
        );

        expect(find.byTooltip('Working'), findsOneWidget);
        final agents = find.byKey(
          const ValueKey('session_card_subagent_badge'),
        );
        expect(agents, findsOneWidget);
        expect(
          find.descendant(of: agents, matching: find.text('3')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: agents,
            matching: find.byIcon(Icons.hub_outlined),
          ),
          findsOneWidget,
        );
        expect(find.byTooltip('3 agents'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('session_card_background_badge')),
          findsNothing,
        );
      },
    );

    testWidgets('shows counts for background shells and monitors', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          RunningSessionCard(
            session: backgroundSession(provider: 'claude', tasks: 3, agents: 1),
            onTap: () {},
          ),
        ),
      );

      expect(find.byTooltip('Ready'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('session_card_subagent_badge')),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );
      final badge = find.byKey(const ValueKey('session_card_background_badge'));
      expect(badge, findsOneWidget);
      expect(
        find.descendant(of: badge, matching: find.text('2')),
        findsOneWidget,
      );
      expect(find.text('Background 2'), findsNothing);
      final running = Theme.of(tester.element(badge))
          .extension<AppColors>()!
          .statusRunning;
      expect(
        tester
            .widget<Icon>(
              find.descendant(
                of: badge,
                matching: find.byIcon(Icons.layers_outlined),
              ),
            )
            .color,
        running,
      );
    });

    testWidgets('places the background badge in the footer row, not header', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          RunningSessionCard(
            session: backgroundSession(
              provider: 'claude',
              status: 'running',
              tasks: 2,
            ),
            onTap: () {},
            onStop: () {},
            onTogglePinned: () {},
          ),
        ),
      );

      final badgeRect = tester.getRect(
        find.byKey(const ValueKey('session_card_background_badge')),
      );
      final projectRect = tester.getRect(find.text('my-app'));
      final pinRect = tester.getRect(
        find.byKey(
          const ValueKey('running_session_pin_bg-claude-running_button'),
        ),
      );
      // The background count sits on the footer row alongside the project
      // badge rather than crowding the header row.
      expect((badgeRect.center.dy - projectRect.center.dy).abs(), lessThan(4));
      expect(badgeRect.top, greaterThan(pinRect.bottom));
    });

    testWidgets('a Codex session with leftover terminals stays Ready', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          RunningSessionCard(
            session: backgroundSession(provider: 'codex', tasks: 2, agents: 1),
            onTap: () {},
          ),
        ),
      );

      expect(find.byTooltip('Ready'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('session_card_subagent_badge')),
        findsNothing,
      );
      final badge = find.byKey(const ValueKey('session_card_background_badge'));
      expect(
        find.descendant(of: badge, matching: find.text('2')),
        findsOneWidget,
      );
    });

    testWidgets('shows compact queue badge when queued input exists', (
      tester,
    ) async {
      final session = SessionInfo(
        id: 'queued-running',
        provider: 'codex',
        projectPath: '/home/user/my-app',
        status: 'running',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
        queuedInput: const QueuedInputItem(
          itemId: 'q1',
          text: 'Follow up after this finishes',
          createdAt: '2026-04-28T00:00:00.000Z',
        ),
      );

      await tester.pumpWidget(
        _wrap(RunningSessionCard(session: session, onTap: () {})),
      );

      expect(find.byKey(const ValueKey('session_card_queue_badge')), findsOne);
      expect(find.text('Queued'), findsNothing);
      expect(find.byIcon(Icons.schedule_send_outlined), findsOneWidget);
      expect(find.text('Follow up after this finishes'), findsNothing);
      // Queue icon lives on the meta row alongside the project badge.
      final queueRect = tester.getRect(
        find.byKey(const ValueKey('session_card_queue_badge')),
      );
      final projectRect = tester.getRect(find.text('my-app'));
      expect((queueRect.center.dy - projectRect.center.dy).abs(), lessThan(4));
    });

    testWidgets('hides queue badge when queued input is absent', (
      tester,
    ) async {
      final session = SessionInfo(
        id: 'no-queue-running',
        provider: 'codex',
        projectPath: '/home/user/my-app',
        status: 'running',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
      );

      await tester.pumpWidget(
        _wrap(RunningSessionCard(session: session, onTap: () {})),
      );

      expect(
        find.byKey(const ValueKey('session_card_queue_badge')),
        findsNothing,
      );
    });

    testWidgets('queue badge coexists with approval status and stop button', (
      tester,
    ) async {
      final session = SessionInfo(
        id: 'approval-queued',
        provider: 'codex',
        projectPath: '/home/user/my-app',
        status: 'waiting_approval',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
        pendingPermission: const PermissionRequestMessage(
          toolUseId: 'tool-1',
          toolName: 'Bash',
          input: {'command': 'npm test'},
        ),
        queuedInput: const QueuedInputItem(
          itemId: 'q1',
          text: 'Follow up after approval',
          createdAt: '2026-04-28T00:00:00.000Z',
        ),
      );

      await tester.pumpWidget(
        _wrap(
          RunningSessionCard(session: session, onTap: () {}, onStop: () {}),
        ),
      );

      expect(find.byTooltip('Needs You: Approve Bash'), findsOneWidget);
      expect(find.text('Needs You'), findsNothing);
      expect(find.byKey(const ValueKey('session_card_queue_badge')), findsOne);
      expect(find.byIcon(Icons.stop_circle_outlined), findsOneWidget);
    });

    testWidgets('shows Working status when session is in plan mode', (
      tester,
    ) async {
      final session = SessionInfo(
        id: 'plan-running',
        projectPath: '/home/user/my-app',
        status: 'running',
        permissionMode: PermissionMode.plan.value,
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
      );

      await tester.pumpWidget(
        _wrap(RunningSessionCard(session: session, onTap: () {})),
      );

      // Plan text badge was removed; plan mode is now indicated by
      // an orbiting light on the status dot (visual only, no key).
      expect(find.byTooltip('Working'), findsOneWidget);
      expect(find.text('No Name'), findsOneWidget);
    });

    testWidgets('shows compact codex settings summary for codex provider', (
      tester,
    ) async {
      final session = SessionInfo(
        id: 'codex-running',
        provider: 'codex',
        projectPath: '/home/user/my-app',
        status: 'running',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
        codexModel: 'gpt-5.3-codex',
        codexSandboxMode: 'workspace-write',
        codexApprovalPolicy: 'on-request',
      );

      await tester.pumpWidget(
        _wrap(RunningSessionCard(session: session, onTap: () {})),
      );

      expect(find.text('GPT-5.3'), findsOneWidget);
      // Default reasoning, standard approval policy, and sandbox-on are omitted
      // in the compact card footer to save horizontal and vertical space.
      expect(find.text('gpt-5.3-codex Default'), findsNothing);
      expect(find.text('On Request'), findsNothing);
      expect(find.text('Sandbox'), findsNothing);
      expect(find.byIcon(Icons.tune), findsNothing);
      expect(find.byIcon(Icons.shield_outlined), findsNothing);
      expect(find.byType(ProviderIcon), findsOneWidget);
    });

    testWidgets(
      'shows sandbox-off warning and hides approval mode on compact codex card',
      (tester) async {
        final session = SessionInfo(
          id: 'codex-danger',
          provider: 'codex',
          projectPath: '/home/user/my-app',
          status: 'running',
          createdAt: DateTime.now().toIso8601String(),
          lastActivityAt: DateTime.now().toIso8601String(),
          codexModel: 'gpt-5.3-codex',
          codexModelReasoningEffort: 'high',
          codexSandboxMode: 'danger-full-access',
          codexApprovalPolicy: 'never',
        );

        await tester.pumpWidget(
          _wrap(RunningSessionCard(session: session, onTap: () {})),
        );

        expect(find.text('GPT-5.3 H'), findsOneWidget);
        expect(find.byIcon(Icons.flash_on), findsNothing);
        expect(find.byIcon(Icons.warning_amber), findsOneWidget);
        expect(find.byTooltip('Sandbox Off'), findsOneWidget);
        expect(find.text('Never Ask'), findsNothing);
        expect(find.text('Sandbox Off'), findsNothing);
      },
    );

    testWidgets(
      'selected running session uses border emphasis without selection fill',
      (tester) async {
        final session = SessionInfo(
          id: 'selected-running',
          projectPath: '/home/user/my-app',
          status: 'running',
          createdAt: DateTime.now().toIso8601String(),
          lastActivityAt: DateTime.now().toIso8601String(),
        );

        await tester.pumpWidget(
          _wrap(
            RunningSessionCard(
              session: session,
              onTap: () {},
              isSelected: true,
            ),
          ),
        );

        final card = tester.widget<Card>(find.byType(Card).first);
        final shape = card.shape! as RoundedRectangleBorder;
        final theme = Theme.of(tester.element(find.byType(Card).first));
        final appColors = theme.extension<AppColors>()!;

        expect(card.color, theme.colorScheme.surfaceContainerHigh);
        expect(shape.side.width, 2.2);
        expect(
          shape.side.color,
          appColors.statusRunning.withValues(alpha: 0.95),
        );
      },
    );

    testWidgets(
      'left-edge status accent renders for working, approval, and unseen ready, but hides for seen ready',
      (tester) async {
        final now = DateTime.now().toIso8601String();

        // Working session: visible, pulsing, statusRunning color.
        await tester.pumpWidget(
          _wrap(
            RunningSessionCard(
              session: SessionInfo(
                id: 'accent-working',
                projectPath: '/home/user/my-app',
                status: 'running',
                createdAt: now,
                lastActivityAt: now,
              ),
              onTap: () {},
            ),
          ),
        );
        var theme = Theme.of(
          tester.element(find.byType(SessionCardStatusAccentLayer)),
        );
        var appColors = theme.extension<AppColors>()!;
        var layer = tester.widget<SessionCardStatusAccentLayer>(
          find.byType(SessionCardStatusAccentLayer),
        );
        expect(layer.visible, isTrue);
        expect(layer.animate, isTrue);
        expect(layer.color, appColors.statusRunning);
        expect(
          find.descendant(
            of: find.byType(SessionCardStatusAccentLayer),
            matching: find.byType(CustomPaint),
          ),
          findsOneWidget,
        );

        // Seen Ready session: hidden, no CustomPaint rendered.
        await tester.pumpWidget(
          _wrap(
            RunningSessionCard(
              session: SessionInfo(
                id: 'accent-seen-ready',
                projectPath: '/home/user/my-app',
                status: 'idle',
                createdAt: now,
                lastActivityAt: now,
              ),
              isUnseen: false,
              onTap: () {},
            ),
          ),
        );
        layer = tester.widget<SessionCardStatusAccentLayer>(
          find.byType(SessionCardStatusAccentLayer),
        );
        expect(layer.visible, isFalse);
        expect(layer.animate, isFalse);
        expect(
          find.descendant(
            of: find.byType(SessionCardStatusAccentLayer),
            matching: find.byType(CustomPaint),
          ),
          findsNothing,
        );

        // Unseen Ready session in light theme: visible, static, onSurface color.
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: RunningSessionCard(
                session: SessionInfo(
                  id: 'accent-unseen-ready',
                  projectPath: '/home/user/my-app',
                  status: 'idle',
                  createdAt: now,
                  lastActivityAt: now,
                ),
                isUnseen: true,
                onTap: () {},
              ),
            ),
          ),
        );
        theme = Theme.of(
          tester.element(find.byType(SessionCardStatusAccentLayer)),
        );
        layer = tester.widget<SessionCardStatusAccentLayer>(
          find.byType(SessionCardStatusAccentLayer),
        );
        expect(layer.visible, isTrue);
        expect(layer.animate, isFalse);
        expect(layer.color, theme.colorScheme.onSurface);
        expect(
          find.descendant(
            of: find.byType(SessionCardStatusAccentLayer),
            matching: find.byType(CustomPaint),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('shows Planning label for running codex plan session', (
      tester,
    ) async {
      final session = SessionInfo(
        id: 'codex-planning',
        provider: 'codex',
        projectPath: '/home/user/my-app',
        status: 'running',
        planMode: true,
        executionMode: ExecutionMode.defaultMode.value,
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
        codexModel: 'gpt-5.4',
      );

      await tester.pumpWidget(
        _wrap(RunningSessionCard(session: session, onTap: () {})),
      );

      expect(find.text('Planning'), findsOneWidget);
      expect(find.text('GPT-5.4'), findsOneWidget);
    });

    testWidgets('shows agent metadata for codex sub-agent sessions', (
      tester,
    ) async {
      final session = SessionInfo(
        id: 'codex-agent',
        provider: 'codex',
        projectPath: '/home/user/my-app',
        status: 'running',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
        agentNickname: 'Atlas',
        agentRole: 'explorer',
      );

      await tester.pumpWidget(
        _wrap(RunningSessionCard(session: session, onTap: () {})),
      );

      expect(find.text('Atlas [explorer]'), findsOneWidget);
      expect(find.byIcon(Icons.smart_toy_outlined), findsOneWidget);
    });

    testWidgets(
      'shows shortened model name without redundant footer plan icon',
      (tester) async {
        final session = SessionInfo(
          id: 'claude-running',
          provider: 'claude',
          projectPath: '/home/user/my-app',
          status: 'running',
          createdAt: DateTime.now().toIso8601String(),
          lastActivityAt: DateTime.now().toIso8601String(),
          permissionMode: 'plan',
          model: 'claude-sonnet-4-20250514',
        );

        await tester.pumpWidget(
          _wrap(RunningSessionCard(session: session, onTap: () {})),
        );

        expect(find.text('Sonnet 4'), findsOneWidget);
        expect(find.byTooltip('claude-sonnet-4-20250514'), findsOneWidget);
        expect(find.byIcon(Icons.map_outlined), findsNothing);
        expect(find.textContaining('default'), findsNothing);
      },
    );

    testWidgets('shows claude effort and fast mode icon in the summary', (
      tester,
    ) async {
      final session = SessionInfo.fromJson({
        'id': 'claude-fast',
        'provider': 'claude',
        'projectPath': '/home/user/my-app',
        'status': 'running',
        'createdAt': DateTime.now().toIso8601String(),
        'lastActivityAt': DateTime.now().toIso8601String(),
        'permissionMode': 'default',
        'model': 'claude-opus-5-5',
        'claudeSettings': {
          'model': 'opus',
          'effort': 'xhigh',
          'fastMode': true,
        },
      });

      await tester.pumpWidget(
        _wrap(RunningSessionCard(session: session, onTap: () {})),
      );

      expect(find.text('Opus 5.5 · XH'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('session_card_fast_mode_icon')),
        findsOneWidget,
      );
      expect(find.byTooltip('Fast'), findsOneWidget);
    });

    testWidgets('omits permission mode icons on compact session card', (
      tester,
    ) async {
      final session = SessionInfo(
        id: 'claude-bypass',
        provider: 'claude',
        projectPath: '/home/user/my-app',
        status: 'running',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
        permissionMode: 'bypassPermissions',
      );

      await tester.pumpWidget(
        _wrap(RunningSessionCard(session: session, onTap: () {})),
      );

      expect(find.byIcon(Icons.lock_open_outlined), findsNothing);
      expect(find.byIcon(Icons.auto_mode), findsNothing);
      expect(find.text('full-access'), findsNothing);
    });

    test('formatCompactModelName compresses provider prefixes and dates', () {
      expect(formatCompactModelName('claude-opus-5-5'), 'Opus 5.5');
      expect(formatCompactModelName('claude-opus-4-6'), 'Opus 4.6');
      expect(formatCompactModelName('claude-fable-5-2'), 'Fable 5.2');
      expect(formatCompactModelName('claude-fable-5-2[1m]'), 'Fable 5.2 1M');
      // Families this code has never heard of still compress.
      expect(formatCompactModelName('claude-newfamily-6'), 'Newfamily 6');
      expect(
        formatCompactModelName('claude-newfamily-6-1-20270101'),
        'Newfamily 6.1',
      );
      expect(formatCompactModelName('claude-opus-4-6[1m]'), 'Opus 4.6 1M');
      expect(formatCompactModelName('claude-sonnet-4-20250514'), 'Sonnet 4');
      expect(
        formatCompactModelName('claude-3-5-sonnet-20241022'),
        'Sonnet 3.5',
      );
      expect(formatCompactModelName('Gemini 4 Neon · High'), '4 Neon · H');
      expect(formatCompactModelName('Gemini 4 Neon · XHigh'), '4 Neon · XH');
      expect(
        formatCompactModelName('Gemini 3.8 Flash · Medium'),
        '3.8 Flash · M',
      );
      expect(formatCompactModelName('Gemini 3.8 Flash'), '3.8 Flash');
      expect(formatCompactModelName('gpt-5.4'), 'GPT-5.4');
      expect(formatCompactModelName('gpt-5.3-codex'), 'GPT-5.3');
      expect(formatCompactModelName('gpt-5.3-codex-spark'), '5.3 Spark');
      expect(formatCompactModelName('gpt-5.4-mini'), '5.4 Mini');
      expect(formatCompactEffortLabel('high'), 'H');
      expect(formatCompactEffortLabel('xhigh'), 'XH');
      expect(formatCompactEffortLabel('X High'), 'XH');
      expect(formatCompactEffortLabel('medium'), 'M');
      expect(formatCompactEffortLabel('low'), 'L');
      expect(formatCompactEffortLabel('minimal'), 'Min');
      expect(formatCompactEffortLabel('max'), 'Max');
    });

    testWidgets('omits default main branch and hides status label when named', (
      tester,
    ) async {
      final session = SessionInfo(
        id: 'named-main',
        projectPath: '/home/user/my-app',
        name: 'App Release Process',
        status: 'running',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
        gitBranch: 'main',
        lastMessage: 'Bridge tests passed.',
      );

      await tester.pumpWidget(
        _wrap(RunningSessionCard(session: session, onTap: () {})),
      );

      expect(find.text('App Release Process'), findsOneWidget);
      expect(find.text('Bridge tests passed.'), findsOneWidget);
      // Working label is conveyed by the animated status dot when named.
      expect(find.text('Working'), findsNothing);
      expect(find.byTooltip('Working'), findsOneWidget);
      // Default branch is omitted when not in a worktree.
      expect(find.text('main'), findsNothing);
      expect(find.byIcon(Icons.fork_right), findsNothing);
    });

    testWidgets('shows worktree icon without branch text when in worktree', (
      tester,
    ) async {
      final session = SessionInfo(
        id: 'worktree-running',
        projectPath: '/home/user/my-app',
        name: 'Worktree task',
        status: 'running',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
        gitBranch: 'feat/wt-branch',
        worktreePath: '/home/user/my-app/.worktrees/wt1',
      );

      await tester.pumpWidget(
        _wrap(RunningSessionCard(session: session, onTap: () {})),
      );

      expect(find.byIcon(Icons.account_tree_outlined), findsOneWidget);
      expect(find.byTooltip('Worktree: feat/wt-branch'), findsOneWidget);
      expect(find.text('feat/wt-branch'), findsNothing);
      expect(find.text('worktree'), findsNothing);
    });

    testWidgets('shows codex plan approval area for ExitPlanMode permission', (
      tester,
    ) async {
      final session = SessionInfo(
        id: 'codex-plan',
        provider: 'codex',
        projectPath: '/home/user/my-app',
        status: 'running',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
        pendingPermission: const PermissionRequestMessage(
          toolUseId: 'tool-codex-plan-1',
          toolName: 'ExitPlanMode',
          input: {'plan': 'Codex plan approval update'},
        ),
      );

      await tester.pumpWidget(
        _wrap(RunningSessionCard(session: session, onTap: () {})),
      );

      expect(find.byTooltip('Needs You: Review plan'), findsOneWidget);
      expect(find.text('Needs You'), findsNothing);
      expect(find.text('No Name'), findsOneWidget);
      expect(find.text('Plan'), findsNothing);
      expect(
        find.byKey(const ValueKey('codex_plan_approval_area')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('approve_button')), findsOneWidget);
      expect(find.byKey(const ValueKey('reject_button')), findsOneWidget);
    });

    testWidgets(
      'omits Needs You text on named approval card and keeps tooltip',
      (tester) async {
        final session = SessionInfo(
          id: 'named-approval',
          provider: 'claude',
          projectPath: '/home/user/ccpocket',
          name: 'API Rate Limits',
          status: 'waiting_approval',
          lastMessage: 'Running the API test suite before merging.',
          createdAt: DateTime.now().toIso8601String(),
          lastActivityAt: DateTime.now().toIso8601String(),
          pendingPermission: const PermissionRequestMessage(
            toolUseId: 'tool-named-bash',
            toolName: 'Bash',
            input: {'command': 'flutter test'},
          ),
        );

        await tester.pumpWidget(
          _wrap(RunningSessionCard(session: session, onTap: () {})),
        );

        expect(find.text('API Rate Limits'), findsOneWidget);
        expect(
          find.text('Running the API test suite before merging.'),
          findsOneWidget,
        );
        expect(find.text('Needs You'), findsNothing);
        expect(find.text('Approve Bash'), findsNothing);
        expect(find.byTooltip('Needs You: Approve Bash'), findsOneWidget);
      },
    );

    testWidgets('shows a compact open action for codex tool suggestions', (
      tester,
    ) async {
      var opened = false;
      final session = SessionInfo(
        id: 'codex-tool-suggestion',
        provider: 'codex',
        projectPath: '/home/user/my-app',
        status: 'waiting_approval',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
        pendingPermission: const PermissionRequestMessage(
          toolUseId: 'approval-0',
          toolName: 'ToolSuggestion',
          input: {
            'toolName': 'GitHub',
            'suggestReason': 'Inspect forks and their changes on GitHub.',
            'installState': 'idle',
          },
        ),
      );

      await tester.pumpWidget(
        _wrap(RunningSessionCard(session: session, onTap: () => opened = true)),
      );

      expect(
        find.byKey(const ValueKey('session_tool_suggestion_area')),
        findsOneWidget,
      );
      expect(find.text('GitHub'), findsOneWidget);
      expect(
        find.text('Inspect forks and their changes on GitHub.'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('approve_button')), findsNothing);

      await tester.tap(find.text('Open'));
      expect(opened, isTrue);
    });

    testWidgets('shows structured codex command approval summary', (
      tester,
    ) async {
      final session = SessionInfo(
        id: 'codex-command',
        provider: 'codex',
        projectPath: '/home/user/my-app',
        status: 'waiting_approval',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
        pendingPermission: const PermissionRequestMessage(
          toolUseId: 'tool-codex-cmd-1',
          toolName: 'Bash',
          input: {
            'command': '/bin/zsh -lc "mise ls flutter"',
            'reason': 'Verify whether Flutter 3.41.6 finished installing',
            'availableDecisions': ['accept', 'acceptForSession', 'decline'],
          },
        ),
      );

      await tester.pumpWidget(
        _wrap(
          RunningSessionCard(
            session: session,
            onTap: () {},
            onApproveAlways: (_) {},
          ),
        ),
      );

      expect(find.text('Command Approval'), findsOneWidget);
      expect(
        find.text('Verify whether Flutter 3.41.6 finished installing'),
        findsOneWidget,
      );
      expect(
        find.text('Why: Verify whether Flutter 3.41.6 finished installing'),
        findsNothing,
      );
      expect(find.text('/bin/zsh -lc "mise ls flutter"'), findsOneWidget);
      expect(
        find.text('Allowed actions: accept, acceptForSession, decline'),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('approve_button')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('approve_always_button')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('reject_button')), findsOneWidget);
      expect(find.text('Approve'), findsOneWidget);
    });

    testWidgets('shows structured MCP approval summary in session card', (
      tester,
    ) async {
      final session = SessionInfo(
        id: 'codex-mcp-approval',
        provider: 'codex',
        projectPath: '/home/user/my-app',
        status: 'waiting_approval',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
        pendingPermission: const PermissionRequestMessage(
          toolUseId: 'approval-1',
          toolName: 'McpElicitation',
          input: {
            'serverName': 'dart-mcp',
            'message': 'Tool call needs your approval. Reason: Potentially unsafe action: launching a local application on user\'s machine.',
            '_meta': {
              'tool_description':
                  'Launches a Flutter application and returns its DTD URI.',
              'tool_params_display': [
                {
                  'name': 'device',
                  'display_name': 'device',
                  'value': 'iPhone 17 Pro',
                },
                {
                  'name': 'root',
                  'display_name': 'project',
                  'value': '/Users/k9i-mini/Workspace/ccpocket/apps/mobile',
                },
                {
                  'name': 'target',
                  'display_name': 'target',
                  'value': 'lib/main.dart',
                },
              ],
            },
            'availableDecisions': ['accept', 'acceptForSession', 'cancel'],
          },
        ),
      );

      await tester.pumpWidget(
        _wrap(RunningSessionCard(session: session, onTap: () {})),
      );

      expect(find.text('MCP: dart-mcp'), findsOneWidget);
      expect(
        find.text('Launches a Flutter application and returns its DTD URI.'),
        findsOneWidget,
      );
      expect(find.text('Server: dart-mcp'), findsOneWidget);
      expect(find.text('Device: iPhone 17 Pro'), findsOneWidget);
      expect(find.text('Target: lib/main.dart'), findsOneWidget);
      expect(
        find.textContaining('Reason: Tool call needs your approval.'),
        findsOneWidget,
      );
    });

    testWidgets('replacement question does not inherit prior selections', (
      tester,
    ) async {
      SessionInfo session(PermissionRequestMessage permission) => SessionInfo(
        id: 'ask-replaced',
        projectPath: '/home/user/my-app',
        status: 'waiting_approval',
        createdAt: '2026-08-25T00:00:00Z',
        lastActivityAt: '2026-08-25T00:00:00Z',
        pendingPermission: permission,
      );

      const oldPermission = PermissionRequestMessage(
        toolUseId: 'ask-old',
        toolName: 'AskUserQuestion',
        input: {
          'questions': [
            {
              'question': 'Old question?',
              'header': 'Old',
              'options': [
                {'label': 'Old choice', 'description': ''},
              ],
              'multiSelect': true,
            },
          ],
        },
      );
      const newPermission = PermissionRequestMessage(
        toolUseId: 'ask-new',
        toolName: 'AskUserQuestion',
        input: {
          'questions': [
            {
              'question': 'New question?',
              'header': 'New',
              'options': [
                {'label': 'New choice', 'description': ''},
              ],
              'multiSelect': true,
            },
          ],
        },
      );

      await tester.pumpWidget(
        _wrap(
          RunningSessionCard(session: session(oldPermission), onTap: () {}),
        ),
      );
      await tester.tap(find.text('Old choice'));
      await tester.pump();
      expect(find.text('Confirm (1)'), findsOneWidget);

      await tester.pumpWidget(
        _wrap(
          RunningSessionCard(session: session(oldPermission), onTap: () {}),
        ),
      );
      await tester.pump();
      expect(find.text('Confirm (1)'), findsOneWidget);

      await tester.pumpWidget(
        _wrap(
          RunningSessionCard(session: session(newPermission), onTap: () {}),
        ),
      );
      await tester.pump();

      expect(find.text('New question?'), findsOneWidget);
      final confirm = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Confirm (0)'),
      );
      expect(confirm.onPressed, isNull);
    });

    testWidgets('ask user custom input does not send on keyboard done', (
      tester,
    ) async {
      String? answered;
      final session = SessionInfo(
        id: 'ask-single-done',
        projectPath: '/home/user/my-app',
        status: 'running',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
        pendingPermission: const PermissionRequestMessage(
          toolUseId: 'ask-tool-1',
          toolName: 'AskUserQuestion',
          input: {
            'questions': [
              {
                'question': 'How should we handle this?',
                'header': 'Approach',
                'options': [
                  {'label': 'A', 'description': ''},
                  {'label': 'B', 'description': ''},
                ],
                'multiSelect': false,
              },
            ],
          },
        ),
      );

      await tester.pumpWidget(
        _wrap(
          RunningSessionCard(
            session: session,
            onTap: () {},
            onAnswer: (_, result) => answered = result,
          ),
        ),
      );

      final otherAnswerButton = tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'Other answer...'),
      );
      otherAnswerButton.onPressed!.call();
      await tester.pump();

      final input = find.byType(TextField);
      await tester.tap(input);
      await tester.enterText(input, 'custom');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(answered, isNull);
    });

    testWidgets('shows ask user area with multiline custom input', (
      tester,
    ) async {
      final session = SessionInfo(
        id: 'ask-single-multiline',
        provider: 'codex',
        projectPath: '/home/user/my-app',
        status: 'waiting_approval',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
        pendingPermission: const PermissionRequestMessage(
          toolUseId: 'ask-tool-multiline',
          toolName: 'AskUserQuestion',
          input: {
            'questions': [
              {
                'question': 'How should we handle this?',
                'header': 'Approach',
                'options': [
                  {'label': 'A', 'description': ''},
                  {'label': 'B', 'description': ''},
                ],
                'multiSelect': false,
              },
            ],
          },
        ),
      );

      await tester.pumpWidget(
        _wrap(RunningSessionCard(session: session, onTap: () {})),
      );

      expect(find.text('Other answer...'), findsOneWidget);
      expect(find.text('Approve'), findsNothing);

      await tester.tap(find.widgetWithText(TextButton, 'Other answer...'));
      await tester.pump();

      final input = tester.widget<TextField>(find.byType(TextField));
      expect(input.minLines, 1);
      expect(input.maxLines, 3);
      expect(input.keyboardType, TextInputType.multiline);
      expect(input.textInputAction, TextInputAction.newline);
    });

    testWidgets(
      'shows a nonblocking Codex question while the session is idle',
      (tester) async {
        final session = SessionInfo(
          id: 'codex-optional-question',
          provider: 'codex',
          projectPath: '/home/user/my-app',
          status: 'idle',
          createdAt: DateTime.now().toIso8601String(),
          lastActivityAt: DateTime.now().toIso8601String(),
          pendingPermission: const PermissionRequestMessage(
            toolUseId: 'codex-optional-question-tool',
            toolName: 'AskUserQuestion',
            input: {
              'isBlocking': false,
              'questions': [
                {
                  'id': 'choice',
                  'question': 'Choose a label?',
                  'header': 'Label',
                  'options': [
                    {'label': 'First', 'description': ''},
                    {'label': 'Second', 'description': ''},
                  ],
                  'multiSelect': false,
                },
              ],
            },
          ),
        );

        await tester.pumpWidget(
          _wrap(RunningSessionCard(session: session, onTap: () {})),
        );

        expect(find.text('Choose a label?'), findsOneWidget);
        expect(find.text('First'), findsOneWidget);
        expect(find.text('Approve'), findsNothing);
      },
    );

    testWidgets('ask user send button is disabled until input exists', (
      tester,
    ) async {
      final session = SessionInfo(
        id: 'ask-single-send',
        projectPath: '/home/user/my-app',
        status: 'running',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
        pendingPermission: const PermissionRequestMessage(
          toolUseId: 'ask-tool-2',
          toolName: 'AskUserQuestion',
          input: {
            'questions': [
              {
                'question': 'How should we handle this?',
                'header': 'Approach',
                'options': [
                  {'label': 'A', 'description': ''},
                  {'label': 'B', 'description': ''},
                ],
                'multiSelect': false,
              },
            ],
          },
        ),
      );

      await tester.pumpWidget(
        _wrap(RunningSessionCard(session: session, onTap: () {})),
      );

      final otherAnswerButton = tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'Other answer...'),
      );
      otherAnswerButton.onPressed!.call();
      await tester.pump();

      FilledButton sendButton() => tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Send'),
      );

      expect(sendButton().onPressed, isNull);

      await tester.enterText(find.byType(TextField), 'x');
      await tester.pump();
      expect(sendButton().onPressed, isNotNull);

      await tester.enterText(find.byType(TextField), '   ');
      await tester.pump();
      expect(sendButton().onPressed, isNull);
    });

    testWidgets('ask user multi-question custom input uses Next button', (
      tester,
    ) async {
      String? answered;
      final session = SessionInfo(
        id: 'ask-multi-next',
        projectPath: '/home/user/my-app',
        status: 'running',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
        pendingPermission: const PermissionRequestMessage(
          toolUseId: 'ask-tool-3',
          toolName: 'AskUserQuestion',
          input: {
            'questions': [
              {
                'question': 'Foreground?',
                'header': 'Foreground',
                'required': true,
                'options': [
                  {'label': 'A', 'description': ''},
                  {'label': 'B', 'description': ''},
                ],
                'multiSelect': false,
              },
              {
                'question': 'Background?',
                'header': 'Background',
                'required': true,
                'options': [
                  {'label': 'C', 'description': ''},
                  {'label': 'D', 'description': ''},
                ],
                'multiSelect': false,
              },
            ],
          },
        ),
      );

      await tester.pumpWidget(
        _wrap(
          RunningSessionCard(
            session: session,
            onTap: () {},
            onAnswer: (_, result) => answered = result,
          ),
        ),
      );

      final otherAnswerButton = tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'Other answer...'),
      );
      otherAnswerButton.onPressed!.call();
      await tester.pump();

      FilledButton nextButton() => tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Next'),
      );

      expect(nextButton().onPressed, isNull);

      await tester.enterText(find.byType(TextField), 'In-app banner');
      await tester.pump();
      expect(nextButton().onPressed, isNotNull);

      nextButton().onPressed!.call();
      await tester.pump();
      expect(answered, isNull);
    });

    testWidgets('submits questions with multi-question answers', (
      tester,
    ) async {
      String? answered;
      final session = SessionInfo(
        id: 'ask-multi-structured',
        projectPath: '/home/user/my-app',
        status: 'waiting_approval',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
        pendingPermission: const PermissionRequestMessage(
          toolUseId: 'ask-multi-structured-tool',
          toolName: 'AskUserQuestion',
          input: {
            'questions': [
              {
                'id': 'foreground',
                'question': 'Foreground?',
                'header': 'Foreground',
                'options': [
                  {'label': 'Choice A', 'value': 'A', 'description': ''},
                ],
                'multiSelect': false,
              },
              {
                'id': 'background',
                'question': 'Background?',
                'header': 'Background',
                'options': [
                  {'label': 'Choice B', 'value': 'B', 'description': ''},
                ],
                'multiSelect': false,
              },
            ],
          },
        ),
      );

      await tester.pumpWidget(
        _wrap(
          RunningSessionCard(
            session: session,
            onTap: () {},
            onAnswer: (_, result) => answered = result,
          ),
        ),
      );

      tester
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, 'Choice A'),
          )
          .onPressed!();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      tester
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, 'Choice B'),
          )
          .onPressed!();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey('ask_submit_summary_button')),
          )
          .onPressed!();
      await tester.pump();

      final result = jsonDecode(answered!) as Map<String, dynamic>;
      expect(result['questions'], [
        {
          'id': 'foreground',
          'question': 'Foreground?',
          'header': 'Foreground',
          'options': [
            {'label': 'Choice A', 'value': 'A', 'description': ''},
          ],
          'multiSelect': false,
        },
        {
          'id': 'background',
          'question': 'Background?',
          'header': 'Background',
          'options': [
            {'label': 'Choice B', 'value': 'B', 'description': ''},
          ],
          'multiSelect': false,
        },
      ]);
      expect(result['answers'], {'Foreground?': 'A', 'Background?': 'B'});
    });

    testWidgets('Codex answers repeated question text by question ID', (
      tester,
    ) async {
      String? answered;
      final session = SessionInfo(
        id: 'ask-codex-repeated-question',
        provider: 'codex',
        projectPath: '/home/user/my-app',
        status: 'waiting_approval',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
        pendingPermission: const PermissionRequestMessage(
          toolUseId: 'ask-codex-repeated-question-tool',
          toolName: 'AskUserQuestion',
          input: {
            'questions': [
              {
                'id': 'first-question',
                'question': 'Which version?',
                'header': 'First',
                'options': [
                  {'label': 'Stable', 'description': ''},
                ],
                'multiSelect': false,
              },
              {
                'id': 'second-question',
                'question': 'Which version?',
                'header': 'Second',
                'options': [
                  {'label': 'Preview', 'description': ''},
                ],
                'multiSelect': false,
              },
            ],
          },
        ),
      );

      await tester.pumpWidget(
        _wrap(
          RunningSessionCard(
            session: session,
            onTap: () {},
            onAnswer: (_, result) => answered = result,
          ),
        ),
      );

      tester
          .widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'Stable'))
          .onPressed!();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      tester
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, 'Preview'),
          )
          .onPressed!();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey('ask_submit_summary_button')),
          )
          .onPressed!();
      await tester.pump();

      final result = jsonDecode(answered!) as Map<String, dynamic>;
      expect(result['answers'], {
        'first-question': 'Stable',
        'second-question': 'Preview',
      });
    });

    testWidgets('submits question context with single-question multi-select', (
      tester,
    ) async {
      String? answered;
      final session = SessionInfo(
        id: 'ask-single-multi-select',
        projectPath: '/home/user/my-app',
        status: 'waiting_approval',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
        pendingPermission: const PermissionRequestMessage(
          toolUseId: 'ask-single-multi-select-tool',
          toolName: 'AskUserQuestion',
          input: {
            'questions': [
              {
                'id': 'channels',
                'question': 'Which channels?',
                'header': 'Channels',
                'options': [
                  {'label': 'Issues', 'value': 'issues', 'description': ''},
                  {
                    'label': 'Pull requests',
                    'value': 'pulls',
                    'description': '',
                  },
                ],
                'multiSelect': true,
              },
            ],
          },
        ),
      );

      await tester.pumpWidget(
        _wrap(
          RunningSessionCard(
            session: session,
            onTap: () {},
            onAnswer: (_, result) => answered = result,
          ),
        ),
      );

      await tester.tap(find.text('Issues'));
      await tester.tap(find.text('Pull requests'));
      await tester.pump();
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Confirm (2)'),
          )
          .onPressed!();
      await tester.pump();

      final result = jsonDecode(answered!) as Map<String, dynamic>;
      expect(result['questions'], [
        {
          'id': 'channels',
          'question': 'Which channels?',
          'header': 'Channels',
          'options': [
            {'label': 'Issues', 'value': 'issues', 'description': ''},
            {'label': 'Pull requests', 'value': 'pulls', 'description': ''},
          ],
          'multiSelect': true,
        },
      ]);
      expect(result['answers'], {
        'Which channels?': ['issues', 'pulls'],
      });
    });

    testWidgets('keys custom multi-select answers by question text', (
      tester,
    ) async {
      String? answered;
      final session = SessionInfo(
        id: 'ask-single-multi-select-custom',
        projectPath: '/home/user/my-app',
        status: 'waiting_approval',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
        pendingPermission: const PermissionRequestMessage(
          toolUseId: 'ask-single-multi-select-custom-tool',
          toolName: 'AskUserQuestion',
          input: {
            'questions': [
              {
                'id': 'channels',
                'question': 'Which channels?',
                'header': 'Channels',
                'options': [
                  {'label': 'Issues', 'value': 'issues', 'description': ''},
                ],
                'multiSelect': true,
              },
            ],
          },
        ),
      );

      await tester.pumpWidget(
        _wrap(
          RunningSessionCard(
            session: session,
            onTap: () {},
            onAnswer: (_, result) => answered = result,
          ),
        ),
      );

      await tester.tap(find.text('Issues'));
      await tester.tap(find.widgetWithText(TextButton, 'Other answer...'));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'Discussions');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Send'));
      await tester.pump();

      final result = jsonDecode(answered!) as Map<String, dynamic>;
      expect(result['answers'], {
        'Which channels?': ['issues', 'Discussions'],
      });
    });

    testWidgets('MCP tool approval prompt uses approval controls', (
      tester,
    ) async {
      var approved = false;
      var approvedAlways = false;
      var rejected = false;
      final session = SessionInfo(
        id: 'ask-mcp-approval',
        provider: 'codex',
        projectPath: '/home/user/my-app',
        status: 'waiting_approval',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
        pendingPermission: const PermissionRequestMessage(
          toolUseId: 'ask-tool-approval',
          toolName: 'McpElicitation',
          input: {
            'questions': [
              {
                'header': 'Approve app tool call?',
                'question':
                    'Allow the revenuecat MCP server to run tool '
                    '"delete-package-from-offering"?',
                'options': [
                  {'label': 'Allow', 'description': ''},
                  {'label': 'Allow for this session', 'description': ''},
                  {'label': 'Always allow', 'description': ''},
                  {'label': 'Cancel', 'description': ''},
                ],
              },
            ],
          },
        ),
      );

      await tester.pumpWidget(
        _wrap(
          RunningSessionCard(
            session: session,
            onTap: () {},
            onApprove: (_, {clearContext = false}) => approved = true,
            onApproveAlways: (_) => approvedAlways = true,
            onReject: (_, {message}) => rejected = true,
          ),
        ),
      );

      expect(find.byTooltip('Needs You: Approve tool call'), findsOneWidget);
      expect(find.text('No Name'), findsOneWidget);
      expect(
        find.text(
          'Allow the revenuecat MCP server to run tool '
          '"delete-package-from-offering"?',
        ),
        findsOneWidget,
      );
      expect(find.text('Allow'), findsNothing);
      expect(find.text('Allow for this session'), findsNothing);
      expect(find.text('Always allow'), findsNothing);
      expect(find.text('Cancel'), findsNothing);
      expect(find.text('Other answer...'), findsNothing);
      expect(find.byType(TextField), findsNothing);
      expect(find.byKey(const ValueKey('approve_button')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('approve_always_button')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('reject_button')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('approve_always_button')));
      await tester.pump();

      expect(approved, isFalse);
      expect(approvedAlways, isTrue);
      expect(rejected, isFalse);
    });

    testWidgets('MCP approval prompt omits session button when unavailable', (
      tester,
    ) async {
      var approved = false;
      var rejected = false;
      final session = SessionInfo(
        id: 'ask-mcp-approval-session-only',
        provider: 'codex',
        projectPath: '/home/user/my-app',
        status: 'waiting_approval',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
        pendingPermission: const PermissionRequestMessage(
          toolUseId: 'ask-tool-approval-session-only',
          toolName: 'McpElicitation',
          input: {
            'questions': [
              {
                'header': 'Approve app tool call?',
                'question': 'Allow this request?',
                'options': [
                  {'label': 'Allow', 'description': ''},
                  {'label': 'Allow for this session', 'description': ''},
                  {'label': 'Cancel', 'description': ''},
                ],
              },
            ],
          },
        ),
      );

      await tester.pumpWidget(
        _wrap(
          RunningSessionCard(
            session: session,
            onTap: () {},
            onApprove: (_, {clearContext = false}) => approved = true,
            onReject: (_, {message}) => rejected = true,
          ),
        ),
      );

      expect(find.byKey(const ValueKey('approve_button')), findsOneWidget);
      expect(find.byKey(const ValueKey('reject_button')), findsOneWidget);
      expect(find.byKey(const ValueKey('approve_always_button')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('approve_button')));
      await tester.pump();

      expect(approved, isTrue);
      expect(rejected, isFalse);
    });

    testWidgets('shows Cancel label when codex approval exposes cancel', (
      tester,
    ) async {
      final session = SessionInfo(
        id: 'codex-command-cancel',
        provider: 'codex',
        projectPath: '/home/user/my-app',
        status: 'waiting_approval',
        createdAt: DateTime.now().toIso8601String(),
        lastActivityAt: DateTime.now().toIso8601String(),
        pendingPermission: const PermissionRequestMessage(
          toolUseId: 'tool-codex-cmd-cancel',
          toolName: 'Bash',
          input: {
            'command': 'git status',
            'availableDecisions': ['accept', 'cancel'],
          },
        ),
      );

      await tester.pumpWidget(
        _wrap(RunningSessionCard(session: session, onTap: () {})),
      );

      expect(find.text('Approve'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Reject'), findsNothing);
      expect(find.byKey(const ValueKey('approve_always_button')), findsNothing);
    });
  });

  group('RecentSessionCard', () {
    testWidgets('always shows an empty pin button and calls toggle', (
      tester,
    ) async {
      final session = RecentSession(
        sessionId: 'pinned-recent',
        firstPrompt: 'prompt',
        created: DateTime.now().toIso8601String(),
        modified: DateTime.now().toIso8601String(),
        gitBranch: 'main',
        projectPath: '/home/user/my-app',
        isSidechain: false,
      );
      var toggles = 0;
      var opens = 0;

      await tester.pumpWidget(
        _wrap(
          RecentSessionCard(
            session: session,
            onTap: () => opens++,
            onTogglePinned: () => toggles++,
          ),
        ),
      );

      final pinButton = find.byKey(
        const ValueKey('recent_session_pin_pinned-recent_button'),
      );
      expect(pinButton, findsOneWidget);
      expect(tester.getSize(pinButton), const Size(28, 18));
      expect(
        find.descendant(
          of: pinButton,
          matching: find.byIcon(Icons.push_pin_outlined),
        ),
        findsOneWidget,
      );
      await tester.tap(pinButton);
      expect(toggles, 1);
      expect(opens, 0);
    });

    testWidgets('shows a filled pin button when pinned', (tester) async {
      final session = RecentSession(
        sessionId: 'filled-recent',
        firstPrompt: 'prompt',
        created: DateTime.now().toIso8601String(),
        modified: DateTime.now().toIso8601String(),
        gitBranch: 'main',
        projectPath: '/home/user/my-app',
        isSidechain: false,
      );

      await tester.pumpWidget(
        _wrap(
          RecentSessionCard(session: session, isPinned: true, onTap: () {}),
        ),
      );

      final pinButton = find.byKey(
        const ValueKey('recent_session_pin_filled-recent_button'),
      );
      expect(
        find.descendant(of: pinButton, matching: find.byIcon(Icons.push_pin)),
        findsOneWidget,
      );
    });

    testWidgets('uses first, last, and summary fields by display mode', (
      tester,
    ) async {
      final session = RecentSession(
        sessionId: 'recent-display-mode',
        summary: 'summary text',
        firstPrompt: 'first prompt text',
        lastPrompt: 'last prompt text',
        created: DateTime.now().toIso8601String(),
        modified: DateTime.now().toIso8601String(),
        gitBranch: 'main',
        projectPath: '/home/user/my-app',
        isSidechain: false,
      );

      await tester.pumpWidget(
        _wrap(
          RecentSessionCard(
            session: session,
            displayMode: SessionDisplayMode.first,
            onTap: () {},
          ),
        ),
      );
      expect(find.text('first prompt text'), findsOneWidget);
      expect(find.text('last prompt text'), findsNothing);
      expect(find.text('summary text'), findsNothing);

      await tester.pumpWidget(
        _wrap(
          RecentSessionCard(
            session: session,
            displayMode: SessionDisplayMode.last,
            onTap: () {},
          ),
        ),
      );
      expect(find.text('last prompt text'), findsOneWidget);
      expect(find.text('first prompt text'), findsNothing);
      expect(find.text('summary text'), findsNothing);

      await tester.pumpWidget(
        _wrap(
          RecentSessionCard(
            session: session,
            displayMode: SessionDisplayMode.summary,
            onTap: () {},
          ),
        ),
      );
      expect(find.text('summary text'), findsOneWidget);
      expect(find.text('first prompt text'), findsNothing);
      expect(find.text('last prompt text'), findsNothing);
    });

    testWidgets('shows compact codex settings summary for codex provider', (
      tester,
    ) async {
      final session = RecentSession(
        sessionId: 'recent-codex',
        provider: 'codex',
        summary: 'summary',
        firstPrompt: 'prompt',
        created: DateTime.now().toIso8601String(),
        modified: DateTime.now().toIso8601String(),
        gitBranch: 'main',
        projectPath: '/home/user/my-app',
        isSidechain: false,
        codexApprovalPolicy: 'on-request',
        codexApprovalsReviewer: 'auto_review',
        codexSandboxMode: 'danger-full-access',
        codexModel: 'gpt-5-codex',
      );

      await tester.pumpWidget(
        _wrap(RecentSessionCard(session: session, onTap: () {})),
      );

      expect(find.text('GPT-5'), findsOneWidget);
      expect(find.byType(ProviderIcon), findsOneWidget);
      expect(find.byIcon(Icons.auto_mode_outlined), findsNothing);
      expect(find.text('Auto Review'), findsNothing);
      expect(find.text('On Request'), findsNothing);
      expect(find.text('Sandbox Off'), findsNothing);
      expect(find.byIcon(Icons.warning_amber), findsOneWidget);
      expect(find.byTooltip('Sandbox Off'), findsOneWidget);
    });

    testWidgets('shows body preview even when session name matches prompt', (
      tester,
    ) async {
      final session = RecentSession(
        sessionId: 'recent-matching-name',
        name: 'Ccpocket Rename Ideas',
        firstPrompt: 'Ccpocket Rename Ideas',
        created: DateTime.now().toIso8601String(),
        modified: DateTime.now().toIso8601String(),
        gitBranch: 'main',
        projectPath: '/home/user/ccpocket',
        isSidechain: false,
      );

      await tester.pumpWidget(
        _wrap(RecentSessionCard(session: session, onTap: () {})),
      );

      expect(find.text('Ccpocket Rename Ideas'), findsNWidgets(2));
      expect(find.text('main'), findsNothing);
    });

    testWidgets('calls onLongPress callback', (tester) async {
      var longPressed = false;
      final session = RecentSession(
        sessionId: 'recent-long-press',
        provider: 'codex',
        summary: 'summary',
        firstPrompt: 'prompt',
        created: DateTime.now().toIso8601String(),
        modified: DateTime.now().toIso8601String(),
        gitBranch: 'main',
        projectPath: '/home/user/my-app',
        isSidechain: false,
      );

      await tester.pumpWidget(
        _wrap(
          RecentSessionCard(
            session: session,
            onTap: () {},
            onLongPress: () => longPressed = true,
          ),
        ),
      );

      await tester.longPress(
        find.byWidgetPredicate(
          (widget) => widget is InkWell && widget.onLongPress != null,
        ),
      );
      await tester.pumpAndSettle();
      expect(longPressed, isTrue);
    });

    testWidgets('calls onShowActions callback on secondary click', (
      tester,
    ) async {
      Offset? menuPosition;
      final session = RecentSession(
        sessionId: 'recent-secondary-click',
        provider: 'codex',
        summary: 'summary',
        firstPrompt: 'prompt',
        created: DateTime.now().toIso8601String(),
        modified: DateTime.now().toIso8601String(),
        gitBranch: 'main',
        projectPath: '/home/user/my-app',
        isSidechain: false,
      );

      await tester.pumpWidget(
        _wrap(
          RecentSessionCard(
            session: session,
            onTap: () {},
            onShowActions: (position) => menuPosition = position,
          ),
        ),
      );

      await tester.tapAt(
        tester.getCenter(find.byType(RecentSessionCard)),
        buttons: kSecondaryMouseButton,
      );

      expect(menuPosition, isNotNull);
    });

    testWidgets(
      'unnamed recent session shows No Name and opens rename on label tap',
      (tester) async {
        var opened = 0;
        var renamed = 0;
        final session = RecentSession(
          sessionId: 'recent-unnamed',
          provider: 'claude',
          firstPrompt: 'Line 1\nLine 2',
          created: DateTime.now().toIso8601String(),
          modified: DateTime.now().toIso8601String(),
          gitBranch: '',
          projectPath: '/home/user/ccpocket',
          isSidechain: false,
        );

        await tester.pumpWidget(
          _wrap(
            RecentSessionCard(
              session: session,
              onTap: () => opened++,
              onRename: () => renamed++,
            ),
          ),
        );

        expect(find.text('No Name'), findsOneWidget);
        expect(find.text('Line 1 Line 2'), findsOneWidget);

        await tester.tap(
          find.byKey(
            const ValueKey('recent_session_unnamed_recent-unnamed_button'),
          ),
        );
        expect(renamed, 1);
        expect(opened, 0);

        await tester.tap(find.text('Line 1 Line 2'));
        expect(opened, 1);
        expect(renamed, 1);
      },
    );

    testWidgets(
      'unnamed recent session with empty prompt shows No Name without placeholder body',
      (tester) async {
        final session = RecentSession(
          sessionId: 'recent-empty',
          provider: 'claude',
          firstPrompt: '',
          created: DateTime.now().toIso8601String(),
          modified: DateTime.now().toIso8601String(),
          gitBranch: '',
          projectPath: '/home/user/mmu',
          isSidechain: false,
        );

        await tester.pumpWidget(
          _wrap(RecentSessionCard(session: session, onTap: () {})),
        );

        expect(find.text('No Name'), findsOneWidget);
        expect(find.text('(no description)'), findsNothing);
      },
    );

    testWidgets(
      'named Antigravity recent session shows 1-line previews across display modes',
      (tester) async {
        final session = RecentSession(
          sessionId: 'recent-agy',
          provider: 'antigravity',
          name: 'Ccpocket Rename Ideas',
          firstPrompt: 'First line\nSecond line',
          lastPrompt: 'Last follow-up prompt',
          summary: 'Assistant summary text',
          created: DateTime.now().toIso8601String(),
          modified: DateTime.now().toIso8601String(),
          gitBranch: '',
          projectPath: '/home/user/ccpocket',
          isSidechain: false,
        );

        await tester.pumpWidget(
          _wrap(
            RecentSessionCard(
              session: session,
              displayMode: SessionDisplayMode.first,
              onTap: () {},
            ),
          ),
        );
        expect(find.text('Ccpocket Rename Ideas'), findsOneWidget);
        expect(find.text('First line Second line'), findsOneWidget);

        await tester.pumpWidget(
          _wrap(
            RecentSessionCard(
              session: session,
              displayMode: SessionDisplayMode.last,
              onTap: () {},
            ),
          ),
        );
        expect(find.text('Last follow-up prompt'), findsOneWidget);

        await tester.pumpWidget(
          _wrap(
            RecentSessionCard(
              session: session,
              displayMode: SessionDisplayMode.summary,
              onTap: () {},
            ),
          ),
        );
        expect(find.text('Assistant summary text'), findsOneWidget);
      },
    );

    testWidgets(
      'unnamed running session shows No Name and opens rename on label tap',
      (tester) async {
        var opened = 0;
        var renamed = 0;
        final session = SessionInfo(
          id: 'running-unnamed',
          provider: 'claude',
          projectPath: '/home/user/ccpocket',
          status: 'idle',
          createdAt: DateTime.now().toIso8601String(),
          lastActivityAt: DateTime.now().toIso8601String(),
          lastMessage: 'Checking session cards',
        );

        await tester.pumpWidget(
          _wrap(
            RunningSessionCard(
              session: session,
              onTap: () => opened++,
              onRename: () => renamed++,
            ),
          ),
        );

        expect(find.text('No Name'), findsOneWidget);
        expect(find.text('Checking session cards'), findsOneWidget);

        await tester.tap(
          find.byKey(
            const ValueKey('running_session_unnamed_running-unnamed_button'),
          ),
        );
        expect(renamed, 1);
        expect(opened, 0);

        await tester.tap(find.text('Checking session cards'));
        expect(opened, 1);
        expect(renamed, 1);
      },
    );
  });
}
