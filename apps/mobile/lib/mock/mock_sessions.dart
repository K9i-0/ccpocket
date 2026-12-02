// ignore_for_file: altive_lints_plugin/avoid_hardcoded_japanese

import '../models/messages.dart';

/// Mock recent sessions for testing project filter and picker UI.
/// 3 projects × 2-3 sessions = 8 total sessions.
final List<RecentSession> mockRecentSessions = [
  RecentSession(
    sessionId: 'mock-sess-1',
    summary: 'Implement slash command improvements',
    firstPrompt: 'スラッシュコマンド改善',

    created: DateTime.now()
        .subtract(const Duration(hours: 1))
        .toIso8601String(),
    modified: DateTime.now()
        .subtract(const Duration(minutes: 30))
        .toIso8601String(),
    gitBranch: 'feat/slash-commands',
    projectPath: '/Users/demo/Workspace/ccpocket',
    isSidechain: false,
  ),
  RecentSession(
    sessionId: 'mock-sess-2',
    summary: 'Fix WebSocket reconnection bug',
    firstPrompt: 'WebSocket reconnection issue',
    created: DateTime.now()
        .subtract(const Duration(hours: 3))
        .toIso8601String(),
    modified: DateTime.now()
        .subtract(const Duration(hours: 2))
        .toIso8601String(),
    gitBranch: 'fix/ws-reconnect',
    projectPath: '/Users/demo/Workspace/ccpocket',
    isSidechain: false,
  ),
  RecentSession(
    sessionId: 'mock-sess-3',
    summary: 'Add dark mode support',
    firstPrompt: 'ダークモード対応して',
    created: DateTime.now()
        .subtract(const Duration(hours: 5))
        .toIso8601String(),
    modified: DateTime.now()
        .subtract(const Duration(hours: 4))
        .toIso8601String(),
    gitBranch: 'feat/dark-mode',
    projectPath: '/Users/demo/Workspace/my-app',
    isSidechain: false,
  ),
  RecentSession(
    sessionId: 'mock-sess-4',
    summary: 'Setup CI/CD pipeline with GitHub Actions',
    firstPrompt: 'Set up CI/CD',
    created: DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
    modified: DateTime.now()
        .subtract(const Duration(hours: 20))
        .toIso8601String(),
    gitBranch: 'chore/ci-cd',
    projectPath: '/Users/demo/Workspace/my-app',
    isSidechain: false,
  ),
  RecentSession(
    sessionId: 'mock-sess-5',
    summary: 'Refactor auth module',
    firstPrompt: '認証モジュールのリファクタ',
    created: DateTime.now()
        .subtract(const Duration(days: 1, hours: 2))
        .toIso8601String(),
    modified: DateTime.now()
        .subtract(const Duration(days: 1, hours: 1))
        .toIso8601String(),
    gitBranch: 'refactor/auth',
    projectPath: '/Users/demo/Workspace/my-app',
    isSidechain: false,
  ),
  RecentSession(
    sessionId: 'mock-sess-6',
    summary: 'Add JSON parser with streaming support',
    firstPrompt: 'Implement streaming JSON parser',
    created: DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
    modified: DateTime.now()
        .subtract(const Duration(days: 1, hours: 20))
        .toIso8601String(),
    gitBranch: 'feat/json-parser',
    projectPath: '/Users/demo/Workspace/cli-tool',
    isSidechain: false,
  ),
  RecentSession(
    sessionId: 'mock-sess-7',
    summary: 'Write unit tests for CLI arguments',
    firstPrompt: 'テスト書いて',
    created: DateTime.now().subtract(const Duration(days: 3)).toIso8601String(),
    modified: DateTime.now()
        .subtract(const Duration(days: 2, hours: 12))
        .toIso8601String(),
    gitBranch: 'test/cli-args',
    projectPath: '/Users/demo/Workspace/cli-tool',
    isSidechain: false,
  ),
  RecentSession(
    sessionId: 'mock-sess-8',
    summary: 'Home screen UI improvements',
    firstPrompt: 'ホーム画面の改善',
    created: DateTime.now()
        .subtract(const Duration(minutes: 15))
        .toIso8601String(),
    modified: DateTime.now()
        .subtract(const Duration(minutes: 5))
        .toIso8601String(),
    gitBranch: 'feat/home-screen',
    projectPath: '/Users/demo/Workspace/ccpocket',
    isSidechain: false,
  ),
];

// ---------------------------------------------------------------------------
// Mock running sessions for session-list approval UI prototyping
// ---------------------------------------------------------------------------

/// Session with a multi-question AskUserQuestion pending.
/// Based on real patterns: project setup decisions (architecture, deployment,
/// package scope).
SessionInfo mockSessionMultiQuestion() => SessionInfo(
  id: 'mock-running-mq',
  provider: 'claude',
  projectPath: '/Users/demo/Workspace/my-app',
  status: 'waiting_approval',
  createdAt: DateTime.now()
      .subtract(const Duration(minutes: 10))
      .toIso8601String(),
  lastActivityAt: DateTime.now()
      .subtract(const Duration(seconds: 30))
      .toIso8601String(),
  gitBranch: 'feat/ci-setup',
  lastMessage: 'I have a few questions about how to set up the CI/CD pipeline.',
  pendingPermission: const PermissionRequestMessage(
    toolUseId: 'tool-ask-mq-1',
    toolName: 'AskUserQuestion',
    input: {
      'questions': [
        {
          'question':
              'Which architecture pattern should we use for the new module?',
          'header': 'Architecture',
          'options': [
            {
              'label': 'Feature-first (Recommended)',
              'description': 'Group by feature with co-located state, widgets, and models.',
            },
            {
              'label': 'Layer-first',
              'description': 'Group by layer (screens/, models/, services/) across features.',
            },
            {
              'label': 'Hybrid',
              'description': 'Feature-first for complex features, shared layer for common code.',
            },
          ],
          'multiSelect': false,
        },
        {
          'question': 'How should we handle the deployment?',
          'header': 'Deploy',
          'options': [
            {
              'label': 'GitHub Actions (Recommended)',
              'description':
                  'CI/CD with GitHub Actions workflow. Free for public repos.',
            },
            {
              'label': 'Codemagic',
              'description':
                  'Flutter-focused CI/CD with built-in code signing.',
            },
          ],
          'multiSelect': false,
        },
        {
          'question':
              'Which platforms should we target for the initial release?',
          'header': 'Platforms',
          'options': [
            {'label': 'iOS', 'description': 'iOS with App Store distribution.'},
            {
              'label': 'Android',
              'description': 'Android with Play Store distribution.',
            },
            {
              'label': 'Web',
              'description': 'Web deployment via Firebase Hosting.',
            },
          ],
          'multiSelect': true,
        },
      ],
    },
  ),
);

/// Session with a single multiSelect AskUserQuestion pending.
/// Based on real patterns: selecting target areas for a refactor or fix.
SessionInfo mockSessionMultiSelect() => SessionInfo(
  id: 'mock-running-ms',
  provider: 'claude',
  projectPath: '/Users/demo/Workspace/ccpocket',
  status: 'waiting_approval',
  createdAt: DateTime.now()
      .subtract(const Duration(minutes: 5))
      .toIso8601String(),
  lastActivityAt: DateTime.now()
      .subtract(const Duration(seconds: 15))
      .toIso8601String(),
  gitBranch: 'refactor/ui-cleanup',
  lastMessage: 'Which areas should I update to use the new design tokens?',
  pendingPermission: const PermissionRequestMessage(
    toolUseId: 'tool-ask-ms-1',
    toolName: 'AskUserQuestion',
    input: {
      'questions': [
        {
          'question':
              'Which areas should I update to use the new design tokens?',
          'header': 'Scope',
          'options': [
            {
              'label': 'AppBar & Navigation',
              'description': 'Top bar, bottom nav, drawer headers.',
            },
            {
              'label': 'Card Components',
              'description': 'Session cards, detail cards, list tiles.',
            },
            {
              'label': 'Form Inputs',
              'description': 'Text fields, dropdowns, toggle switches.',
            },
            {
              'label': 'All of the above',
              'description': 'Apply design tokens across the entire app.',
            },
          ],
          'multiSelect': true,
        },
      ],
    },
  ),
);

/// Sessions waiting for tool approval (for batch approval demo).
/// Based on real patterns: test execution, file editing, git operations.
List<SessionInfo> mockSessionsBatchApproval() => [
  SessionInfo(
    id: 'mock-running-ba-1',
    provider: 'claude',
    projectPath: '/Users/demo/Workspace/my-app',
    status: 'waiting_approval',
    createdAt: DateTime.now()
        .subtract(const Duration(minutes: 8))
        .toIso8601String(),
    lastActivityAt: DateTime.now()
        .subtract(const Duration(seconds: 20))
        .toIso8601String(),
    gitBranch: 'feat/api',
    lastMessage: 'Running tests to verify the API changes.',
    pendingPermission: const PermissionRequestMessage(
      toolUseId: 'tool-bash-ba-1',
      toolName: 'Bash',
      input: {'command': 'cd apps/mobile && flutter test test/services/'},
    ),
  ),
  SessionInfo(
    id: 'mock-running-ba-2',
    provider: 'claude',
    projectPath: '/Users/demo/Workspace/ccpocket',
    status: 'waiting_approval',
    createdAt: DateTime.now()
        .subtract(const Duration(minutes: 12))
        .toIso8601String(),
    lastActivityAt: DateTime.now()
        .subtract(const Duration(seconds: 10))
        .toIso8601String(),
    gitBranch: 'fix/build',
    lastMessage: 'Need to update the pubspec.yaml dependencies.',
    pendingPermission: const PermissionRequestMessage(
      toolUseId: 'tool-edit-ba-2',
      toolName: 'Edit',
      input: {
        'file_path': 'apps/mobile/pubspec.yaml',
        'old_string': "  http: ^1.1.0",
        'new_string': "  http: ^1.2.1",
      },
    ),
  ),
  SessionInfo(
    id: 'mock-running-ba-3',
    provider: 'codex',
    projectPath: '/Users/demo/Workspace/cli-tool',
    status: 'waiting_approval',
    createdAt: DateTime.now()
        .subtract(const Duration(minutes: 3))
        .toIso8601String(),
    lastActivityAt: DateTime.now()
        .subtract(const Duration(seconds: 5))
        .toIso8601String(),
    gitBranch: 'feat/parser',
    lastMessage: 'Checking git status before commit.',
    pendingPermission: const PermissionRequestMessage(
      toolUseId: 'tool-bash-ba-3',
      toolName: 'Bash',
      input: {'command': 'git diff --stat HEAD'},
    ),
  ),
];

// ---------------------------------------------------------------------------
// Mock single-question AskUserQuestion session
// ---------------------------------------------------------------------------

/// Session with a single-question single-select AskUserQuestion pending.
/// The most common real-world pattern: a simple choice with (Recommended).
SessionInfo mockSessionSingleQuestion() => SessionInfo(
  id: 'mock-running-sq',
  provider: 'claude',
  projectPath: '/Users/demo/Workspace/my-app',
  status: 'waiting_approval',
  createdAt: DateTime.now()
      .subtract(const Duration(minutes: 7))
      .toIso8601String(),
  lastActivityAt: DateTime.now()
      .subtract(const Duration(seconds: 12))
      .toIso8601String(),
  gitBranch: 'feat/config',
  lastMessage: 'How should we structure the configuration?',
  pendingPermission: const PermissionRequestMessage(
    toolUseId: 'tool-ask-sq-1',
    toolName: 'AskUserQuestion',
    input: {
      'questions': [
        {
          'question':
              'How should we structure the configuration for this project?',
          'header': 'Config',
          'options': [
            {
              'label': 'YAML file (Recommended)',
              'description': 'Human-readable config in config.yaml with environment overrides.',
            },
            {
              'label': 'Environment variables',
              'description':
                  'Twelve-factor style config via .env file and process.env.',
            },
            {
              'label': 'JSON with schema',
              'description': 'Typed JSON config with JSON Schema validation.',
            },
          ],
          'multiSelect': false,
        },
      ],
    },
  ),
);

// ---------------------------------------------------------------------------
// Mock ExitPlanMode session
// ---------------------------------------------------------------------------

/// Session with an ExitPlanMode pending (plan review approval).
SessionInfo mockSessionPlanApproval() => SessionInfo(
  id: 'mock-running-plan',
  provider: 'claude',
  projectPath: '/Users/demo/Workspace/my-app',
  status: 'waiting_approval',
  createdAt: DateTime.now()
      .subtract(const Duration(minutes: 15))
      .toIso8601String(),
  lastActivityAt: DateTime.now()
      .subtract(const Duration(seconds: 45))
      .toIso8601String(),
  gitBranch: 'feat/notifications',
  lastMessage: 'I\'ve designed the implementation plan for push notifications.',
  pendingPermission: const PermissionRequestMessage(
    toolUseId: 'tool-plan-exit-1',
    toolName: 'ExitPlanMode',
    input: {'plan': 'Push Notification Implementation Plan'},
  ),
);

// ---------------------------------------------------------------------------
// All statuses scenario — every visual status in one list
// ---------------------------------------------------------------------------

/// All session status variants for visual confirmation.
/// Covers: Running, Running+Plan, Compacting, NeedsYou (tool/ask/plan),
/// Ready, Ready+Plan.
List<SessionInfo> mockSessionsAllStatuses() => [
  // Working — running
  SessionInfo(
    id: 'mock-status-running',
    provider: 'claude',
    projectPath: '/Users/demo/Workspace/my-app',
    status: 'running',
    createdAt: DateTime.now()
        .subtract(const Duration(minutes: 5))
        .toIso8601String(),
    lastActivityAt: DateTime.now()
        .subtract(const Duration(seconds: 3))
        .toIso8601String(),
    gitBranch: 'feat/api',
    lastMessage: 'Implementing the new REST API endpoints.',
  ),
  // Working — running + queued input
  SessionInfo(
    id: 'mock-status-running-queued',
    provider: 'codex',
    projectPath: '/Users/demo/Workspace/ccpocket',
    status: 'running',
    createdAt: DateTime.now()
        .subtract(const Duration(minutes: 6))
        .toIso8601String(),
    lastActivityAt: DateTime.now()
        .subtract(const Duration(seconds: 6))
        .toIso8601String(),
    gitBranch: 'feat/session-queue',
    lastMessage: 'Updating the session list card UI.',
    codexModel: 'gpt-5.5',
    codexModelReasoningEffort: 'high',
    codexApprovalPolicy: 'on-request',
    codexSandboxMode: 'workspace-write',
    queuedInput: const QueuedInputItem(
      itemId: 'mock-queued-input',
      text: 'Follow up after the current turn finishes.',
      createdAt: '2026-05-01T02:00:00.000Z',
      imageCount: 1,
    ),
  ),
  // Working — running + Plan badge
  SessionInfo(
    id: 'mock-status-running-plan',
    provider: 'claude',
    projectPath: '/Users/demo/Workspace/my-app',
    status: 'running',
    permissionMode: 'plan',
    createdAt: DateTime.now()
        .subtract(const Duration(minutes: 8))
        .toIso8601String(),
    lastActivityAt: DateTime.now()
        .subtract(const Duration(seconds: 10))
        .toIso8601String(),
    gitBranch: 'feat/auth',
    lastMessage: 'Designing the authentication flow.',
  ),
  // Working — compacting
  SessionInfo(
    id: 'mock-status-compacting',
    provider: 'claude',
    projectPath: '/Users/demo/Workspace/ccpocket',
    status: 'compacting',
    createdAt: DateTime.now()
        .subtract(const Duration(minutes: 20))
        .toIso8601String(),
    lastActivityAt: DateTime.now()
        .subtract(const Duration(seconds: 5))
        .toIso8601String(),
    gitBranch: 'feat/long-session',
    lastMessage: 'Summarizing conversation context.',
  ),
  // Needs You — tool approval
  SessionInfo(
    id: 'mock-status-tool-approval',
    provider: 'claude',
    projectPath: '/Users/demo/Workspace/my-app',
    status: 'waiting_approval',
    createdAt: DateTime.now()
        .subtract(const Duration(minutes: 3))
        .toIso8601String(),
    lastActivityAt: DateTime.now()
        .subtract(const Duration(seconds: 8))
        .toIso8601String(),
    gitBranch: 'feat/tests',
    lastMessage: 'Running the test suite.',
    pendingPermission: const PermissionRequestMessage(
      toolUseId: 'tool-status-bash',
      toolName: 'Bash',
      input: {'command': 'flutter test'},
    ),
  ),
  // Needs You — AskUserQuestion
  SessionInfo(
    id: 'mock-status-ask',
    provider: 'claude',
    projectPath: '/Users/demo/Workspace/my-app',
    status: 'waiting_approval',
    createdAt: DateTime.now()
        .subtract(const Duration(minutes: 6))
        .toIso8601String(),
    lastActivityAt: DateTime.now()
        .subtract(const Duration(seconds: 15))
        .toIso8601String(),
    gitBranch: 'feat/config',
    lastMessage: 'Which database should we use?',
    pendingPermission: const PermissionRequestMessage(
      toolUseId: 'tool-status-ask',
      toolName: 'AskUserQuestion',
      input: {
        'questions': [
          {
            'question': 'Which database should we use?',
            'header': 'DB',
            'options': [
              {'label': 'SQLite', 'description': 'Local embedded database.'},
              {'label': 'PostgreSQL', 'description': 'Full relational DB.'},
            ],
            'multiSelect': false,
          },
        ],
      },
    ),
  ),
  // Needs You — ExitPlanMode
  SessionInfo(
    id: 'mock-status-plan',
    provider: 'claude',
    projectPath: '/Users/demo/Workspace/ccpocket',
    status: 'waiting_approval',
    permissionMode: 'plan',
    createdAt: DateTime.now()
        .subtract(const Duration(minutes: 12))
        .toIso8601String(),
    lastActivityAt: DateTime.now()
        .subtract(const Duration(seconds: 30))
        .toIso8601String(),
    gitBranch: 'feat/refactor',
    lastMessage: 'Plan is ready for review.',
    pendingPermission: const PermissionRequestMessage(
      toolUseId: 'tool-status-plan',
      toolName: 'ExitPlanMode',
      input: {'plan': 'Refactor plan'},
    ),
  ),
  // Ready — idle
  SessionInfo(
    id: 'mock-status-idle',
    provider: 'claude',
    projectPath: '/Users/demo/Workspace/cli-tool',
    status: 'idle',
    createdAt: DateTime.now()
        .subtract(const Duration(hours: 1))
        .toIso8601String(),
    lastActivityAt: DateTime.now()
        .subtract(const Duration(minutes: 30))
        .toIso8601String(),
    gitBranch: 'main',
    lastMessage: 'All tasks completed successfully.',
  ),
  // Ready — idle + Plan badge
  SessionInfo(
    id: 'mock-status-idle-plan',
    provider: 'codex',
    projectPath: '/Users/demo/Workspace/cli-tool',
    status: 'idle',
    permissionMode: 'plan',
    createdAt: DateTime.now()
        .subtract(const Duration(hours: 2))
        .toIso8601String(),
    lastActivityAt: DateTime.now()
        .subtract(const Duration(hours: 1))
        .toIso8601String(),
    gitBranch: 'feat/parser',
    lastMessage: 'Finished implementing the parser.',
  ),
];

// ---------------------------------------------------------------------------
// All approval UIs scenario — every approval variant in one list
// ---------------------------------------------------------------------------

/// All approval UI variants for visual confirmation.
/// Covers: Tool (Bash), Tool (Edit), AskUser single, AskUser multi-select,
/// AskUser multi-question, ExitPlanMode (Claude), ExitPlanMode (Codex),
/// Codex Bash (2/3 choices), Codex FileChange, Codex MCP.
List<SessionInfo> mockSessionsAllApprovals() => [
  // Tool approval — Bash
  SessionInfo(
    id: 'mock-approval-bash',
    provider: 'claude',
    projectPath: '/Users/demo/Workspace/my-app',
    status: 'waiting_approval',
    createdAt: DateTime.now()
        .subtract(const Duration(minutes: 2))
        .toIso8601String(),
    lastActivityAt: DateTime.now()
        .subtract(const Duration(seconds: 5))
        .toIso8601String(),
    gitBranch: 'feat/deploy',
    lastMessage: 'Deploying to staging environment.',
    pendingPermission: const PermissionRequestMessage(
      toolUseId: 'tool-all-bash',
      toolName: 'Bash',
      input: {'command': 'npm run deploy:staging'},
    ),
  ),
  // Tool approval — Edit
  SessionInfo(
    id: 'mock-approval-edit',
    provider: 'claude',
    projectPath: '/Users/demo/Workspace/ccpocket',
    status: 'waiting_approval',
    createdAt: DateTime.now()
        .subtract(const Duration(minutes: 4))
        .toIso8601String(),
    lastActivityAt: DateTime.now()
        .subtract(const Duration(seconds: 8))
        .toIso8601String(),
    gitBranch: 'fix/typo',
    lastMessage: 'Fixing a typo in the README.',
    pendingPermission: const PermissionRequestMessage(
      toolUseId: 'tool-all-edit',
      toolName: 'Edit',
      input: {
        'file_path': 'README.md',
        'old_string': 'recieve',
        'new_string': 'receive',
      },
    ),
  ),
  // AskUser — single select
  mockSessionSingleQuestion(),
  // AskUser — multi select
  mockSessionMultiSelect(),
  // AskUser — multi question
  mockSessionMultiQuestion(),
  // Plan approval — Claude
  mockSessionPlanApproval(),
  // Plan approval — Codex
  mockSessionCodexPlanApproval(),
  // Codex — Bash approval (2 choices)
  mockSessionCodexBashApprovalTwoChoices(),
  // Codex — Bash approval (3 choices)
  mockSessionCodexBashApprovalThreeChoices(),
  // Codex — FileChange approval
  mockSessionCodexFileChangeApproval(),
  // Codex — MCP tool approval (ApprovalBar)
  mockSessionCodexMcpApproval(),
];

SessionInfo _mockSessionCodexBashApproval({
  required String id,
  required String toolUseId,
  required String lastMessage,
  required List<String> availableDecisions,
}) => SessionInfo(
  id: id,
  provider: 'codex',
  projectPath: '/Users/demo/Workspace/ccpocket',
  status: 'waiting_approval',
  createdAt: DateTime.now()
      .subtract(const Duration(minutes: 6))
      .toIso8601String(),
  lastActivityAt: DateTime.now()
      .subtract(const Duration(seconds: 10))
      .toIso8601String(),
  gitBranch: 'feat/codex-bash',
  lastMessage: lastMessage,
  codexModel: 'o3',
  codexSandboxMode: 'workspace-write',
  codexApprovalPolicy: 'on-request',
  pendingPermission: PermissionRequestMessage(
    toolUseId: toolUseId,
    toolName: 'Bash',
    input: {
      'command': 'cd apps/mobile && flutter test',
      'cwd': '/Users/demo/Workspace/ccpocket',
      'availableDecisions': availableDecisions,
    },
  ),
);

/// Session with a 2-choice Bash command pending approval for Codex.
SessionInfo mockSessionCodexBashApprovalTwoChoices() =>
    _mockSessionCodexBashApproval(
      id: 'mock-running-codex-bash-2',
      toolUseId: 'tool-codex-bash-sl-2',
      lastMessage: 'Verifying the widget tests before proceeding.',
      availableDecisions: const ['accept', 'decline'],
    );

/// Session with a 3-choice Bash command pending approval for Codex.
SessionInfo mockSessionCodexBashApprovalThreeChoices() =>
    _mockSessionCodexBashApproval(
      id: 'mock-running-codex-bash-3',
      toolUseId: 'tool-codex-bash-sl-3',
      lastMessage: 'Running tests to verify the implementation.',
      availableDecisions: const ['accept', 'acceptForSession', 'decline'],
    );

/// Backward-compatible default Codex Bash approval mock.
SessionInfo mockSessionCodexBashApproval() =>
    mockSessionCodexBashApprovalThreeChoices();

/// Session with a FileChange pending approval for Codex.
SessionInfo mockSessionCodexFileChangeApproval() => SessionInfo(
  id: 'mock-running-codex-fc',
  provider: 'codex',
  projectPath: '/Users/demo/Workspace/my-app',
  status: 'waiting_approval',
  createdAt: DateTime.now()
      .subtract(const Duration(minutes: 9))
      .toIso8601String(),
  lastActivityAt: DateTime.now()
      .subtract(const Duration(seconds: 15))
      .toIso8601String(),
  gitBranch: 'feat/codex-fc',
  lastMessage: 'Updating configuration files.',
  codexModel: 'o3',
  codexSandboxMode: 'workspace-write',
  codexApprovalPolicy: 'on-request',
  pendingPermission: const PermissionRequestMessage(
    toolUseId: 'tool-codex-fc-sl-1',
    toolName: 'FileChange',
    input: {
      'changes': [
        {
          'file': 'lib/config.dart',
          'description': 'Update API endpoint configuration',
        },
        {'file': 'lib/constants.dart', 'description': 'Add new feature flags'},
      ],
      'reason': 'Updating configuration for new API version',
    },
  ),
);

/// Session with an MCP tool approval pending for Codex.
/// Uses AskUserQuestion with MCP approval header to trigger ApprovalBar.
SessionInfo mockSessionCodexMcpApproval() => SessionInfo(
  id: 'mock-running-codex-mcp',
  provider: 'codex',
  projectPath: '/Users/demo/Workspace/cli-tool',
  status: 'waiting_approval',
  createdAt: DateTime.now()
      .subtract(const Duration(minutes: 4))
      .toIso8601String(),
  lastActivityAt: DateTime.now()
      .subtract(const Duration(seconds: 8))
      .toIso8601String(),
  gitBranch: 'feat/mcp-integration',
  lastMessage: 'Requesting MCP tool access for database query.',
  codexModel: 'o3',
  codexSandboxMode: 'workspace-write',
  codexApprovalPolicy: 'on-request',
  pendingPermission: const PermissionRequestMessage(
    toolUseId: 'tool-codex-mcp-sl-1',
    toolName: 'McpElicitation',
    input: {
      'questions': [
        {
          'question':
              'Tool call: postgres.query(sql: "SELECT * FROM users LIMIT 10")',
          'header': 'Approve app tool call?',
          'options': [
            {'label': 'Allow', 'description': 'Run the tool and continue.'},
            {
              'label': 'Allow for this session',
              'description':
                  'Run the tool and remember this choice for this session.',
            },
            {
              'label': 'Always allow',
              'description': 'Run the tool and remember this choice for future tool calls.',
            },
            {'label': 'Cancel', 'description': 'Cancel this tool call.'},
          ],
          'multiSelect': false,
        },
      ],
    },
  ),
);

/// Session with an ExitPlanMode pending for Codex.
/// Used to verify Codex-specific plan approval UI in session list.
SessionInfo mockSessionCodexPlanApproval() => SessionInfo(
  id: 'mock-running-codex-plan',
  provider: 'codex',
  projectPath: '/Users/demo/Workspace/ccpocket',
  status: 'waiting_approval',
  createdAt: DateTime.now()
      .subtract(const Duration(minutes: 11))
      .toIso8601String(),
  lastActivityAt: DateTime.now()
      .subtract(const Duration(seconds: 20))
      .toIso8601String(),
  gitBranch: 'feat/codex-plan-ui',
  lastMessage: 'I drafted the plan and need your approval before coding.',
  codexModel: 'gpt-5-codex',
  codexSandboxMode: 'workspace-write',
  codexApprovalPolicy: 'on-request',
  pendingPermission: const PermissionRequestMessage(
    toolUseId: 'tool-codex-plan-exit-1',
    toolName: 'ExitPlanMode',
    input: {'plan': 'Codex plan approval update'},
  ),
);

/// Running sessions covering Claude, Codex, and Antigravity with session
/// names, settings, background/subagent counts, and approval states.
List<SessionInfo> mockSessionsAllProviders() => [
  SessionInfo(
    id: 'mock-provider-antigravity',
    provider: 'antigravity',
    projectPath: '/Users/dev/projects/ccpocket',
    name: 'Mac Environment AI Automation Tool Research',
    status: 'running',
    permissionMode: 'auto',
    createdAt: DateTime.now()
        .subtract(const Duration(minutes: 6))
        .toIso8601String(),
    lastActivityAt: DateTime.now()
        .subtract(const Duration(seconds: 4))
        .toIso8601String(),
    gitBranch: 'main',
    lastMessage: '2つの候補を調査しました。結論から言うと、これらは競合ではなく役割が明確に異なる補完関係にあります。',
    antigravitySettings: const AntigravitySettings(
      model: 'gemini-4-neon-high',
      baseModel: 'gemini-4-neon',
      thoughtLevel: 'High',
      models: [
        AntigravityModel(
          id: 'gemini-4-neon-high',
          name: 'Gemini 4 Neon · High',
        ),
      ],
      contextUsage: AntigravityContextUsage(used: 60000, size: 1000000),
    ),
  ),
  SessionInfo(
    id: 'mock-provider-claude',
    provider: 'claude',
    projectPath: '/Users/dev/projects/ccpocket',
    name: 'App Release Process',
    status: 'running',
    model: 'claude-opus-4-6',
    claudeEffort: 'high',
    permissionMode: 'plan',
    backgroundTaskCount: 3,
    backgroundAgentCount: 2,
    createdAt: DateTime.now()
        .subtract(const Duration(minutes: 12))
        .toIso8601String(),
    lastActivityAt: DateTime.now()
        .subtract(const Duration(seconds: 12))
        .toIso8601String(),
    gitBranch: 'feat/compact-cards',
    lastMessage: 'Bridge のテスト（82ファイル / 2777テスト）がすべて通過しました。型チェックとビルドの完了を待っています。',
  ),
  SessionInfo(
    id: 'mock-provider-codex',
    provider: 'codex',
    projectPath: '/Users/dev/projects/web-store',
    name: 'Stripe Checkout Redesign',
    status: 'running',
    backgroundTaskCount: 2,
    createdAt: DateTime.now()
        .subtract(const Duration(minutes: 9))
        .toIso8601String(),
    lastActivityAt: DateTime.now()
        .subtract(const Duration(minutes: 2))
        .toIso8601String(),
    gitBranch: 'feat/checkout',
    worktreePath: '/Users/dev/projects/web-store/.worktrees/checkout',
    codexModel: 'gpt-5.4',
    codexModelReasoningEffort: 'high',
    codexServiceTier: 'fast',
    codexSandboxMode: 'workspace-write',
    queuedInput: const QueuedInputItem(
      itemId: 'mock-provider-queued',
      text: 'Run visual regression checks next',
      createdAt: '2026-12-03T06:00:00.000Z',
    ),
    lastMessage: 'Refactoring the checkout flow and running unit tests.',
  ),
  SessionInfo(
    id: 'mock-provider-ready-bg',
    provider: 'claude',
    projectPath: '/Users/dev/projects/api-server',
    name: 'Investigate WebSocket Reconnect',
    status: 'idle',
    model: 'claude-sonnet-4-6',
    backgroundTaskCount: 2,
    backgroundAgentCount: 2,
    createdAt: DateTime.now()
        .subtract(const Duration(minutes: 18))
        .toIso8601String(),
    lastActivityAt: DateTime.now()
        .subtract(const Duration(minutes: 1))
        .toIso8601String(),
    gitBranch: 'main',
    lastMessage: 'Primary patch is ready; subagents are finishing log audits.',
  ),
  SessionInfo(
    id: 'mock-provider-approval',
    provider: 'codex',
    projectPath: '/Users/dev/projects/api-server',
    name: 'API Rate Limits',
    status: 'waiting_approval',
    codexModel: 'gpt-5.4',
    codexSandboxMode: 'workspace-write',
    createdAt: DateTime.now()
        .subtract(const Duration(minutes: 4))
        .toIso8601String(),
    lastActivityAt: DateTime.now()
        .subtract(const Duration(seconds: 30))
        .toIso8601String(),
    gitBranch: 'feat/rate-limits',
    lastMessage: 'Running the API test suite before merging.',
    pendingPermission: const PermissionRequestMessage(
      toolUseId: 'tool-provider-bash',
      toolName: 'Bash',
      input: {'command': 'pnpm test -- api/rate-limit'},
    ),
  ),
];
