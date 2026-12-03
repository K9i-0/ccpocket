// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

/// generated route for
/// [AdaptiveHomeScreen]
class AdaptiveHomeRoute extends PageRouteInfo<AdaptiveHomeRouteArgs> {
  AdaptiveHomeRoute({
    Key? key,
    ValueNotifier<ConnectionParams?>? deepLinkNotifier,
    List<RecentSession>? debugRecentSessions,
    WorkspaceSessionSelection? initialSession,
    List<PageRouteInfo>? children,
  }) : super(
         AdaptiveHomeRoute.name,
         args: AdaptiveHomeRouteArgs(
           key: key,
           deepLinkNotifier: deepLinkNotifier,
           debugRecentSessions: debugRecentSessions,
           initialSession: initialSession,
         ),
         initialChildren: children,
       );

  static const String name = 'AdaptiveHomeRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AdaptiveHomeRouteArgs>(
        orElse: () => const AdaptiveHomeRouteArgs(),
      );
      return AdaptiveHomeScreen(
        key: args.key,
        deepLinkNotifier: args.deepLinkNotifier,
        debugRecentSessions: args.debugRecentSessions,
        initialSession: args.initialSession,
      );
    },
  );
}

class AdaptiveHomeRouteArgs {
  const AdaptiveHomeRouteArgs({
    this.key,
    this.deepLinkNotifier,
    this.debugRecentSessions,
    this.initialSession,
  });

  final Key? key;

  final ValueNotifier<ConnectionParams?>? deepLinkNotifier;

  final List<RecentSession>? debugRecentSessions;

  final WorkspaceSessionSelection? initialSession;

  @override
  String toString() {
    return 'AdaptiveHomeRouteArgs{key: $key, deepLinkNotifier: $deepLinkNotifier, debugRecentSessions: $debugRecentSessions, initialSession: $initialSession}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AdaptiveHomeRouteArgs) return false;
    return key == other.key &&
        deepLinkNotifier == other.deepLinkNotifier &&
        const ListEquality<RecentSession>().equals(
          debugRecentSessions,
          other.debugRecentSessions,
        ) &&
        initialSession == other.initialSession;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      deepLinkNotifier.hashCode ^
      const ListEquality<RecentSession>().hash(debugRecentSessions) ^
      initialSession.hashCode;
}

/// generated route for
/// [AuthHelpScreen]
class AuthHelpRoute extends PageRouteInfo<void> {
  const AuthHelpRoute({List<PageRouteInfo>? children})
    : super(AuthHelpRoute.name, initialChildren: children);

  static const String name = 'AuthHelpRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const AuthHelpScreen();
    },
  );
}

/// generated route for
/// [ChangelogScreen]
class ChangelogRoute extends PageRouteInfo<void> {
  const ChangelogRoute({List<PageRouteInfo>? children})
    : super(ChangelogRoute.name, initialChildren: children);

  static const String name = 'ChangelogRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ChangelogScreen();
    },
  );
}

/// generated route for
/// [DebugScreen]
class DebugRoute extends PageRouteInfo<void> {
  const DebugRoute({List<PageRouteInfo>? children})
    : super(DebugRoute.name, initialChildren: children);

  static const String name = 'DebugRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const DebugScreen();
    },
  );
}

/// generated route for
/// [ExploreScreen]
class ExploreRoute extends PageRouteInfo<ExploreRouteArgs> {
  ExploreRoute({
    Key? key,
    required String sessionId,
    required String projectPath,
    List<String> initialFiles = const [],
    String initialPath = '',
    List<String> recentPeekedFiles = const [],
    bool embedded = false,
    VoidCallback? onClose,
    ValueChanged<ExploreScreenResult>? onResultChanged,
    List<PageRouteInfo>? children,
  }) : super(
         ExploreRoute.name,
         args: ExploreRouteArgs(
           key: key,
           sessionId: sessionId,
           projectPath: projectPath,
           initialFiles: initialFiles,
           initialPath: initialPath,
           recentPeekedFiles: recentPeekedFiles,
           embedded: embedded,
           onClose: onClose,
           onResultChanged: onResultChanged,
         ),
         initialChildren: children,
       );

  static const String name = 'ExploreRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ExploreRouteArgs>();
      return ExploreScreen(
        key: args.key,
        sessionId: args.sessionId,
        projectPath: args.projectPath,
        initialFiles: args.initialFiles,
        initialPath: args.initialPath,
        recentPeekedFiles: args.recentPeekedFiles,
        embedded: args.embedded,
        onClose: args.onClose,
        onResultChanged: args.onResultChanged,
      );
    },
  );
}

class ExploreRouteArgs {
  const ExploreRouteArgs({
    this.key,
    required this.sessionId,
    required this.projectPath,
    this.initialFiles = const [],
    this.initialPath = '',
    this.recentPeekedFiles = const [],
    this.embedded = false,
    this.onClose,
    this.onResultChanged,
  });

  final Key? key;

  final String sessionId;

  final String projectPath;

  final List<String> initialFiles;

  final String initialPath;

  final List<String> recentPeekedFiles;

  final bool embedded;

  final VoidCallback? onClose;

  final ValueChanged<ExploreScreenResult>? onResultChanged;

  @override
  String toString() {
    return 'ExploreRouteArgs{key: $key, sessionId: $sessionId, projectPath: $projectPath, initialFiles: $initialFiles, initialPath: $initialPath, recentPeekedFiles: $recentPeekedFiles, embedded: $embedded, onClose: $onClose, onResultChanged: $onResultChanged}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ExploreRouteArgs) return false;
    return key == other.key &&
        sessionId == other.sessionId &&
        projectPath == other.projectPath &&
        const ListEquality<String>().equals(initialFiles, other.initialFiles) &&
        initialPath == other.initialPath &&
        const ListEquality<String>().equals(
          recentPeekedFiles,
          other.recentPeekedFiles,
        ) &&
        embedded == other.embedded &&
        onClose == other.onClose &&
        onResultChanged == other.onResultChanged;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      sessionId.hashCode ^
      projectPath.hashCode ^
      const ListEquality<String>().hash(initialFiles) ^
      initialPath.hashCode ^
      const ListEquality<String>().hash(recentPeekedFiles) ^
      embedded.hashCode ^
      onClose.hashCode ^
      onResultChanged.hashCode;
}

/// generated route for
/// [GalleryScreen]
class GalleryRoute extends PageRouteInfo<GalleryRouteArgs> {
  GalleryRoute({
    Key? key,
    String? sessionId,
    bool embedded = false,
    bool showAppBar = true,
    VoidCallback? onBack,
    VoidCallback? onClose,
    List<PageRouteInfo>? children,
  }) : super(
         GalleryRoute.name,
         args: GalleryRouteArgs(
           key: key,
           sessionId: sessionId,
           embedded: embedded,
           showAppBar: showAppBar,
           onBack: onBack,
           onClose: onClose,
         ),
         initialChildren: children,
       );

  static const String name = 'GalleryRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<GalleryRouteArgs>(
        orElse: () => const GalleryRouteArgs(),
      );
      return GalleryScreen(
        key: args.key,
        sessionId: args.sessionId,
        embedded: args.embedded,
        showAppBar: args.showAppBar,
        onBack: args.onBack,
        onClose: args.onClose,
      );
    },
  );
}

class GalleryRouteArgs {
  const GalleryRouteArgs({
    this.key,
    this.sessionId,
    this.embedded = false,
    this.showAppBar = true,
    this.onBack,
    this.onClose,
  });

  final Key? key;

  final String? sessionId;

  final bool embedded;

  final bool showAppBar;

  final VoidCallback? onBack;

  final VoidCallback? onClose;

  @override
  String toString() {
    return 'GalleryRouteArgs{key: $key, sessionId: $sessionId, embedded: $embedded, showAppBar: $showAppBar, onBack: $onBack, onClose: $onClose}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! GalleryRouteArgs) return false;
    return key == other.key &&
        sessionId == other.sessionId &&
        embedded == other.embedded &&
        showAppBar == other.showAppBar &&
        onBack == other.onBack &&
        onClose == other.onClose;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      sessionId.hashCode ^
      embedded.hashCode ^
      showAppBar.hashCode ^
      onBack.hashCode ^
      onClose.hashCode;
}

/// generated route for
/// [GitScreen]
class GitRoute extends PageRouteInfo<GitRouteArgs> {
  GitRoute({
    Key? key,
    String? initialDiff,
    String? projectPath,
    String? title,
    String? worktreePath,
    String? sessionId,
    bool embedded = false,
    VoidCallback? onClose,
    ValueChanged<DiffSelection>? onRequestChange,
    ValueChanged<String>? onFilePeekOpened,
    Widget? header,
    List<PageRouteInfo>? children,
  }) : super(
         GitRoute.name,
         args: GitRouteArgs(
           key: key,
           initialDiff: initialDiff,
           projectPath: projectPath,
           title: title,
           worktreePath: worktreePath,
           sessionId: sessionId,
           embedded: embedded,
           onClose: onClose,
           onRequestChange: onRequestChange,
           onFilePeekOpened: onFilePeekOpened,
           header: header,
         ),
         initialChildren: children,
       );

  static const String name = 'GitRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<GitRouteArgs>(
        orElse: () => const GitRouteArgs(),
      );
      return GitScreen(
        key: args.key,
        initialDiff: args.initialDiff,
        projectPath: args.projectPath,
        title: args.title,
        worktreePath: args.worktreePath,
        sessionId: args.sessionId,
        embedded: args.embedded,
        onClose: args.onClose,
        onRequestChange: args.onRequestChange,
        onFilePeekOpened: args.onFilePeekOpened,
        header: args.header,
      );
    },
  );
}

class GitRouteArgs {
  const GitRouteArgs({
    this.key,
    this.initialDiff,
    this.projectPath,
    this.title,
    this.worktreePath,
    this.sessionId,
    this.embedded = false,
    this.onClose,
    this.onRequestChange,
    this.onFilePeekOpened,
    this.header,
  });

  final Key? key;

  final String? initialDiff;

  final String? projectPath;

  final String? title;

  final String? worktreePath;

  final String? sessionId;

  final bool embedded;

  final VoidCallback? onClose;

  final ValueChanged<DiffSelection>? onRequestChange;

  final ValueChanged<String>? onFilePeekOpened;

  final Widget? header;

  @override
  String toString() {
    return 'GitRouteArgs{key: $key, initialDiff: $initialDiff, projectPath: $projectPath, title: $title, worktreePath: $worktreePath, sessionId: $sessionId, embedded: $embedded, onClose: $onClose, onRequestChange: $onRequestChange, onFilePeekOpened: $onFilePeekOpened, header: $header}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! GitRouteArgs) return false;
    return key == other.key &&
        initialDiff == other.initialDiff &&
        projectPath == other.projectPath &&
        title == other.title &&
        worktreePath == other.worktreePath &&
        sessionId == other.sessionId &&
        embedded == other.embedded &&
        onClose == other.onClose &&
        onRequestChange == other.onRequestChange &&
        onFilePeekOpened == other.onFilePeekOpened &&
        header == other.header;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      initialDiff.hashCode ^
      projectPath.hashCode ^
      title.hashCode ^
      worktreePath.hashCode ^
      sessionId.hashCode ^
      embedded.hashCode ^
      onClose.hashCode ^
      onRequestChange.hashCode ^
      onFilePeekOpened.hashCode ^
      header.hashCode;
}

/// generated route for
/// [LicensesScreen]
class LicensesRoute extends PageRouteInfo<void> {
  const LicensesRoute({List<PageRouteInfo>? children})
    : super(LicensesRoute.name, initialChildren: children);

  static const String name = 'LicensesRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const LicensesScreen();
    },
  );
}

/// generated route for
/// [MockPreviewScreen]
class MockPreviewRoute extends PageRouteInfo<void> {
  const MockPreviewRoute({List<PageRouteInfo>? children})
    : super(MockPreviewRoute.name, initialChildren: children);

  static const String name = 'MockPreviewRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const MockPreviewScreen();
    },
  );
}

/// generated route for
/// [QrScanScreen]
class QrScanRoute extends PageRouteInfo<void> {
  const QrScanRoute({List<PageRouteInfo>? children})
    : super(QrScanRoute.name, initialChildren: children);

  static const String name = 'QrScanRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const QrScanScreen();
    },
  );
}

/// generated route for
/// [SessionLinkScreen]
class SessionLinkRoute extends PageRouteInfo<SessionLinkRouteArgs> {
  SessionLinkRoute({
    Key? key,
    required String sessionId,
    String provider = 'claude',
    String? fallbackSessionId,
    List<PageRouteInfo>? children,
  }) : super(
         SessionLinkRoute.name,
         args: SessionLinkRouteArgs(
           key: key,
           sessionId: sessionId,
           provider: provider,
           fallbackSessionId: fallbackSessionId,
         ),
         initialChildren: children,
       );

  static const String name = 'SessionLinkRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SessionLinkRouteArgs>();
      return SessionLinkScreen(
        key: args.key,
        sessionId: args.sessionId,
        provider: args.provider,
        fallbackSessionId: args.fallbackSessionId,
      );
    },
  );
}

class SessionLinkRouteArgs {
  const SessionLinkRouteArgs({
    this.key,
    required this.sessionId,
    this.provider = 'claude',
    this.fallbackSessionId,
  });

  final Key? key;

  final String sessionId;

  final String provider;

  final String? fallbackSessionId;

  @override
  String toString() {
    return 'SessionLinkRouteArgs{key: $key, sessionId: $sessionId, provider: $provider, fallbackSessionId: $fallbackSessionId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SessionLinkRouteArgs) return false;
    return key == other.key &&
        sessionId == other.sessionId &&
        provider == other.provider &&
        fallbackSessionId == other.fallbackSessionId;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      sessionId.hashCode ^
      provider.hashCode ^
      fallbackSessionId.hashCode;
}

/// generated route for
/// [SettingsScreen]
class SettingsRoute extends PageRouteInfo<SettingsRouteArgs> {
  SettingsRoute({
    Key? key,
    SettingsCategory? initialCategory,
    bool focusConnection = false,
    bool focusSupport = false,
    bool focusUsage = false,
    bool focusAppUpdate = false,
    bool embedded = false,
    VoidCallback? onBack,
    LocalBridgeCubit Function()? createLocalBridgeCubit,
    List<PageRouteInfo>? children,
  }) : super(
         SettingsRoute.name,
         args: SettingsRouteArgs(
           key: key,
           initialCategory: initialCategory,
           focusConnection: focusConnection,
           focusSupport: focusSupport,
           focusUsage: focusUsage,
           focusAppUpdate: focusAppUpdate,
           embedded: embedded,
           onBack: onBack,
           createLocalBridgeCubit: createLocalBridgeCubit,
         ),
         initialChildren: children,
       );

  static const String name = 'SettingsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SettingsRouteArgs>(
        orElse: () => const SettingsRouteArgs(),
      );
      return SettingsScreen(
        key: args.key,
        initialCategory: args.initialCategory,
        focusConnection: args.focusConnection,
        focusSupport: args.focusSupport,
        focusUsage: args.focusUsage,
        focusAppUpdate: args.focusAppUpdate,
        embedded: args.embedded,
        onBack: args.onBack,
        createLocalBridgeCubit: args.createLocalBridgeCubit,
      );
    },
  );
}

class SettingsRouteArgs {
  const SettingsRouteArgs({
    this.key,
    this.initialCategory,
    this.focusConnection = false,
    this.focusSupport = false,
    this.focusUsage = false,
    this.focusAppUpdate = false,
    this.embedded = false,
    this.onBack,
    this.createLocalBridgeCubit,
  });

  final Key? key;

  final SettingsCategory? initialCategory;

  final bool focusConnection;

  final bool focusSupport;

  final bool focusUsage;

  final bool focusAppUpdate;

  final bool embedded;

  final VoidCallback? onBack;

  final LocalBridgeCubit Function()? createLocalBridgeCubit;

  @override
  String toString() {
    return 'SettingsRouteArgs{key: $key, initialCategory: $initialCategory, focusConnection: $focusConnection, focusSupport: $focusSupport, focusUsage: $focusUsage, focusAppUpdate: $focusAppUpdate, embedded: $embedded, onBack: $onBack, createLocalBridgeCubit: $createLocalBridgeCubit}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SettingsRouteArgs) return false;
    return key == other.key &&
        initialCategory == other.initialCategory &&
        focusConnection == other.focusConnection &&
        focusSupport == other.focusSupport &&
        focusUsage == other.focusUsage &&
        focusAppUpdate == other.focusAppUpdate &&
        embedded == other.embedded &&
        onBack == other.onBack;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      initialCategory.hashCode ^
      focusConnection.hashCode ^
      focusSupport.hashCode ^
      focusUsage.hashCode ^
      focusAppUpdate.hashCode ^
      embedded.hashCode ^
      onBack.hashCode;
}

/// generated route for
/// [SetupGuideScreen]
class SetupGuideRoute extends PageRouteInfo<SetupGuideRouteArgs> {
  SetupGuideRoute({
    Key? key,
    bool embedded = false,
    VoidCallback? onBack,
    VoidCallback? onClose,
    bool? localBridgeOverride,
    SetupGuidePlatform? platformOverride,
    List<PageRouteInfo>? children,
  }) : super(
         SetupGuideRoute.name,
         args: SetupGuideRouteArgs(
           key: key,
           embedded: embedded,
           onBack: onBack,
           onClose: onClose,
           localBridgeOverride: localBridgeOverride,
           platformOverride: platformOverride,
         ),
         initialChildren: children,
       );

  static const String name = 'SetupGuideRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SetupGuideRouteArgs>(
        orElse: () => const SetupGuideRouteArgs(),
      );
      return SetupGuideScreen(
        key: args.key,
        embedded: args.embedded,
        onBack: args.onBack,
        onClose: args.onClose,
        localBridgeOverride: args.localBridgeOverride,
        platformOverride: args.platformOverride,
      );
    },
  );
}

class SetupGuideRouteArgs {
  const SetupGuideRouteArgs({
    this.key,
    this.embedded = false,
    this.onBack,
    this.onClose,
    this.localBridgeOverride,
    this.platformOverride,
  });

  final Key? key;

  final bool embedded;

  final VoidCallback? onBack;

  final VoidCallback? onClose;

  final bool? localBridgeOverride;

  final SetupGuidePlatform? platformOverride;

  @override
  String toString() {
    return 'SetupGuideRouteArgs{key: $key, embedded: $embedded, onBack: $onBack, onClose: $onClose, localBridgeOverride: $localBridgeOverride, platformOverride: $platformOverride}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SetupGuideRouteArgs) return false;
    return key == other.key &&
        embedded == other.embedded &&
        onBack == other.onBack &&
        onClose == other.onClose &&
        localBridgeOverride == other.localBridgeOverride &&
        platformOverride == other.platformOverride;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      embedded.hashCode ^
      onBack.hashCode ^
      onClose.hashCode ^
      localBridgeOverride.hashCode ^
      platformOverride.hashCode;
}

/// generated route for
/// [SupporterScreen]
class SupporterRoute extends PageRouteInfo<void> {
  const SupporterRoute({List<PageRouteInfo>? children})
    : super(SupporterRoute.name, initialChildren: children);

  static const String name = 'SupporterRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SupporterScreen();
    },
  );
}

/// generated route for
/// [WorkspaceClaudeSessionScreen]
class ClaudeSessionRoute extends PageRouteInfo<ClaudeSessionRouteArgs> {
  ClaudeSessionRoute({
    Key? key,
    required String sessionId,
    Provider provider = Provider.claude,
    String? projectPath,
    SessionWorkspaceInfo? workspace,
    String? gitBranch,
    String? worktreePath,
    bool isPending = false,
    String? initialPermissionMode,
    String? initialSandboxMode,
    ValueNotifier<SystemMessage?>? pendingSessionCreated,
    VoidCallback? onBackToSessions,
    bool hideSessionBackButton = false,
    List<PageRouteInfo>? children,
  }) : super(
         ClaudeSessionRoute.name,
         args: ClaudeSessionRouteArgs(
           key: key,
           sessionId: sessionId,
           provider: provider,
           projectPath: projectPath,
           workspace: workspace,
           gitBranch: gitBranch,
           worktreePath: worktreePath,
           isPending: isPending,
           initialPermissionMode: initialPermissionMode,
           initialSandboxMode: initialSandboxMode,
           pendingSessionCreated: pendingSessionCreated,
           onBackToSessions: onBackToSessions,
           hideSessionBackButton: hideSessionBackButton,
         ),
         initialChildren: children,
       );

  static const String name = 'ClaudeSessionRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<ClaudeSessionRouteArgs>();
      return WorkspaceClaudeSessionScreen(
        key: args.key,
        sessionId: args.sessionId,
        provider: args.provider,
        projectPath: args.projectPath,
        workspace: args.workspace,
        gitBranch: args.gitBranch,
        worktreePath: args.worktreePath,
        isPending: args.isPending,
        initialPermissionMode: args.initialPermissionMode,
        initialSandboxMode: args.initialSandboxMode,
        pendingSessionCreated: args.pendingSessionCreated,
        onBackToSessions: args.onBackToSessions,
        hideSessionBackButton: args.hideSessionBackButton,
      );
    },
  );
}

class ClaudeSessionRouteArgs {
  const ClaudeSessionRouteArgs({
    this.key,
    required this.sessionId,
    this.provider = Provider.claude,
    this.projectPath,
    this.workspace,
    this.gitBranch,
    this.worktreePath,
    this.isPending = false,
    this.initialPermissionMode,
    this.initialSandboxMode,
    this.pendingSessionCreated,
    this.onBackToSessions,
    this.hideSessionBackButton = false,
  });

  final Key? key;

  final String sessionId;

  final Provider provider;

  final String? projectPath;

  final SessionWorkspaceInfo? workspace;

  final String? gitBranch;

  final String? worktreePath;

  final bool isPending;

  final String? initialPermissionMode;

  final String? initialSandboxMode;

  final ValueNotifier<SystemMessage?>? pendingSessionCreated;

  final VoidCallback? onBackToSessions;

  final bool hideSessionBackButton;

  @override
  String toString() {
    return 'ClaudeSessionRouteArgs{key: $key, sessionId: $sessionId, provider: $provider, projectPath: $projectPath, workspace: $workspace, gitBranch: $gitBranch, worktreePath: $worktreePath, isPending: $isPending, initialPermissionMode: $initialPermissionMode, initialSandboxMode: $initialSandboxMode, pendingSessionCreated: $pendingSessionCreated, onBackToSessions: $onBackToSessions, hideSessionBackButton: $hideSessionBackButton}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ClaudeSessionRouteArgs) return false;
    return key == other.key &&
        sessionId == other.sessionId &&
        provider == other.provider &&
        projectPath == other.projectPath &&
        workspace == other.workspace &&
        gitBranch == other.gitBranch &&
        worktreePath == other.worktreePath &&
        isPending == other.isPending &&
        initialPermissionMode == other.initialPermissionMode &&
        initialSandboxMode == other.initialSandboxMode &&
        pendingSessionCreated == other.pendingSessionCreated &&
        onBackToSessions == other.onBackToSessions &&
        hideSessionBackButton == other.hideSessionBackButton;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      sessionId.hashCode ^
      provider.hashCode ^
      projectPath.hashCode ^
      workspace.hashCode ^
      gitBranch.hashCode ^
      worktreePath.hashCode ^
      isPending.hashCode ^
      initialPermissionMode.hashCode ^
      initialSandboxMode.hashCode ^
      pendingSessionCreated.hashCode ^
      onBackToSessions.hashCode ^
      hideSessionBackButton.hashCode;
}

/// generated route for
/// [WorkspaceCodexSessionScreen]
class CodexSessionRoute extends PageRouteInfo<CodexSessionRouteArgs> {
  CodexSessionRoute({
    Key? key,
    required String sessionId,
    String? projectPath,
    SessionWorkspaceInfo? workspace,
    String? gitBranch,
    String? worktreePath,
    bool isPending = false,
    String? initialSandboxMode,
    String? initialPermissionMode,
    String? initialApprovalPolicy,
    String? initialApprovalsReviewer,
    ValueNotifier<SystemMessage?>? pendingSessionCreated,
    VoidCallback? onBackToSessions,
    bool hideSessionBackButton = false,
    List<PageRouteInfo>? children,
  }) : super(
         CodexSessionRoute.name,
         args: CodexSessionRouteArgs(
           key: key,
           sessionId: sessionId,
           projectPath: projectPath,
           workspace: workspace,
           gitBranch: gitBranch,
           worktreePath: worktreePath,
           isPending: isPending,
           initialSandboxMode: initialSandboxMode,
           initialPermissionMode: initialPermissionMode,
           initialApprovalPolicy: initialApprovalPolicy,
           initialApprovalsReviewer: initialApprovalsReviewer,
           pendingSessionCreated: pendingSessionCreated,
           onBackToSessions: onBackToSessions,
           hideSessionBackButton: hideSessionBackButton,
         ),
         initialChildren: children,
       );

  static const String name = 'CodexSessionRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<CodexSessionRouteArgs>();
      return WorkspaceCodexSessionScreen(
        key: args.key,
        sessionId: args.sessionId,
        projectPath: args.projectPath,
        workspace: args.workspace,
        gitBranch: args.gitBranch,
        worktreePath: args.worktreePath,
        isPending: args.isPending,
        initialSandboxMode: args.initialSandboxMode,
        initialPermissionMode: args.initialPermissionMode,
        initialApprovalPolicy: args.initialApprovalPolicy,
        initialApprovalsReviewer: args.initialApprovalsReviewer,
        pendingSessionCreated: args.pendingSessionCreated,
        onBackToSessions: args.onBackToSessions,
        hideSessionBackButton: args.hideSessionBackButton,
      );
    },
  );
}

class CodexSessionRouteArgs {
  const CodexSessionRouteArgs({
    this.key,
    required this.sessionId,
    this.projectPath,
    this.workspace,
    this.gitBranch,
    this.worktreePath,
    this.isPending = false,
    this.initialSandboxMode,
    this.initialPermissionMode,
    this.initialApprovalPolicy,
    this.initialApprovalsReviewer,
    this.pendingSessionCreated,
    this.onBackToSessions,
    this.hideSessionBackButton = false,
  });

  final Key? key;

  final String sessionId;

  final String? projectPath;

  final SessionWorkspaceInfo? workspace;

  final String? gitBranch;

  final String? worktreePath;

  final bool isPending;

  final String? initialSandboxMode;

  final String? initialPermissionMode;

  final String? initialApprovalPolicy;

  final String? initialApprovalsReviewer;

  final ValueNotifier<SystemMessage?>? pendingSessionCreated;

  final VoidCallback? onBackToSessions;

  final bool hideSessionBackButton;

  @override
  String toString() {
    return 'CodexSessionRouteArgs{key: $key, sessionId: $sessionId, projectPath: $projectPath, workspace: $workspace, gitBranch: $gitBranch, worktreePath: $worktreePath, isPending: $isPending, initialSandboxMode: $initialSandboxMode, initialPermissionMode: $initialPermissionMode, initialApprovalPolicy: $initialApprovalPolicy, initialApprovalsReviewer: $initialApprovalsReviewer, pendingSessionCreated: $pendingSessionCreated, onBackToSessions: $onBackToSessions, hideSessionBackButton: $hideSessionBackButton}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CodexSessionRouteArgs) return false;
    return key == other.key &&
        sessionId == other.sessionId &&
        projectPath == other.projectPath &&
        workspace == other.workspace &&
        gitBranch == other.gitBranch &&
        worktreePath == other.worktreePath &&
        isPending == other.isPending &&
        initialSandboxMode == other.initialSandboxMode &&
        initialPermissionMode == other.initialPermissionMode &&
        initialApprovalPolicy == other.initialApprovalPolicy &&
        initialApprovalsReviewer == other.initialApprovalsReviewer &&
        pendingSessionCreated == other.pendingSessionCreated &&
        onBackToSessions == other.onBackToSessions &&
        hideSessionBackButton == other.hideSessionBackButton;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      sessionId.hashCode ^
      projectPath.hashCode ^
      workspace.hashCode ^
      gitBranch.hashCode ^
      worktreePath.hashCode ^
      isPending.hashCode ^
      initialSandboxMode.hashCode ^
      initialPermissionMode.hashCode ^
      initialApprovalPolicy.hashCode ^
      initialApprovalsReviewer.hashCode ^
      pendingSessionCreated.hashCode ^
      onBackToSessions.hashCode ^
      hideSessionBackButton.hashCode;
}

/// generated route for
/// [WorkspacePlaceholderScreen]
class WorkspacePlaceholderRoute extends PageRouteInfo<void> {
  const WorkspacePlaceholderRoute({List<PageRouteInfo>? children})
    : super(WorkspacePlaceholderRoute.name, initialChildren: children);

  static const String name = 'WorkspacePlaceholderRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const WorkspacePlaceholderScreen();
    },
  );
}
