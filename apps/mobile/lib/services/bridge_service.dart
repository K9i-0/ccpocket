import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../core/logger.dart';
import '../models/chat_display_filter.dart';
import '../models/messages.dart';
import '../models/offline_pending_action.dart';
import '../models/protocol_version.dart';
import '../utils/network_endpoint.dart';
import 'bridge_service_base.dart';
import 'session_pending_input_state.dart';
import 'session_runtime_store.dart';
import 'bridge_service_helpers.dart';

enum SessionLinkResolveSupport { resolved, unsupported, unavailable }

class SessionLinkResolveResult {
  final SessionLinkResolveSupport support;
  final SessionLinkResolutionMessage? resolution;

  const SessionLinkResolveResult._(this.support, this.resolution);

  const SessionLinkResolveResult.resolved(
    SessionLinkResolutionMessage resolution,
  ) : this._(SessionLinkResolveSupport.resolved, resolution);

  const SessionLinkResolveResult.unsupported()
    : this._(SessionLinkResolveSupport.unsupported, null);

  const SessionLinkResolveResult.unavailable()
    : this._(SessionLinkResolveSupport.unavailable, null);
}

class BridgeService implements BridgeServiceBase {
  void Function(ClientMessage message)? onOutgoingMessage;
  FutureOr<void> Function()? onDisconnect;

  WebSocketChannel? _channel;
  StreamSubscription? _channelSub;
  final _messageController = StreamController<ServerMessage>.broadcast();
  final _taggedMessageController =
      StreamController<(ServerMessage, String?)>.broadcast();
  final _connectionController =
      StreamController<BridgeConnectionState>.broadcast();
  final _authRejectionController =
      StreamController<BridgeAuthRejection?>.broadcast();
  final _sessionListController =
      StreamController<List<SessionInfo>>.broadcast();
  final _sessionStoppedController = StreamController<String>.broadcast();
  final _recentSessionsController =
      StreamController<List<RecentSession>>.broadcast();
  final _galleryController = StreamController<List<GalleryImage>>.broadcast();
  final Map<String, _GalleryScopeState> _galleryScopeStates = {};
  final _fileListController = StreamController<List<String>>.broadcast();
  final _fileListMessageController =
      StreamController<FileListMessage>.broadcast();
  final Map<String, _FileListScopeState> _fileListScopeStates = {};
  final Map<String, String> _pendingFileListProjectsByRequestId = {};
  final Map<String, String> _latestFileListRequestIdsByProject = {};
  final Map<String, String> _queuedLegacyFileListProjects = {};
  final _projectHistoryController = StreamController<List<String>>.broadcast();
  final _projectsController = StreamController<ProjectsMessage>.broadcast();
  final _codexAutoReviewPolicyController = StreamController<bool>.broadcast();
  final _diffResultController = StreamController<DiffResultMessage>.broadcast();
  final _diffImageResultController =
      StreamController<DiffImageResultMessage>.broadcast();
  final _worktreeListController =
      StreamController<WorktreeListMessage>.broadcast();
  final Map<String, String> _pendingWorktreeListProjectsByRequestId = {};
  final Map<String, String> _latestWorktreeListRequestIdsByProject = {};
  final Map<String, String> _queuedLegacyWorktreeListProjects = {};
  final Map<String, ({String projectPath, String worktreePath})>
  _pendingWorktreeRemoveRequestsById = {};
  final Map<String, ({String projectPath, String worktreePath})>
  _queuedLegacyWorktreeRemoveRequests = {};
  final Map<String, Timer> _worktreeRemoveTimeoutTimers = {};
  bool _legacyWorktreeRemoveFamilyQuarantined = false;
  final _windowListController = StreamController<List<WindowInfo>>.broadcast();
  final _screenshotResultController =
      StreamController<ScreenshotResultMessage>.broadcast();
  final _offlinePendingActionsController =
      StreamController<List<OfflinePendingAction>>.broadcast();
  final _debugBundleController =
      StreamController<DebugBundleMessage>.broadcast();
  final _usageController = StreamController<UsageResultMessage>.broadcast();
  final _recordingListController =
      StreamController<RecordingListMessage>.broadcast();
  final _recordingContentController =
      StreamController<RecordingContentMessage>.broadcast();
  final _backupResultController =
      StreamController<PromptHistoryBackupResultMessage>.broadcast();
  final _restoreResultController =
      StreamController<PromptHistoryRestoreResultMessage>.broadcast();
  final _backupInfoController =
      StreamController<PromptHistoryBackupInfoMessage>.broadcast();
  final _promptHistorySyncController =
      StreamController<PromptHistorySyncResultMessage>.broadcast();
  final _promptHistoryMutationController =
      StreamController<PromptHistoryMutationResultMessage>.broadcast();
  final _promptHistoryStatusController =
      StreamController<PromptHistoryStatusMessage>.broadcast();
  final _fileContentController =
      StreamController<FileContentMessage>.broadcast();
  // ---- Git Operations (Phase 1-3) ----
  final _gitStageResultController =
      StreamController<GitStageResultMessage>.broadcast();
  final _gitUnstageResultController =
      StreamController<GitUnstageResultMessage>.broadcast();
  final _gitUnstageHunksResultController =
      StreamController<GitUnstageHunksResultMessage>.broadcast();
  final _gitCommitResultController =
      StreamController<GitCommitResultMessage>.broadcast();
  final _gitPushResultController =
      StreamController<GitPushResultMessage>.broadcast();
  final _gitBranchesResultController =
      StreamController<GitBranchesResultMessage>.broadcast();
  final _gitCreateBranchResultController =
      StreamController<GitCreateBranchResultMessage>.broadcast();
  final _gitCheckoutBranchResultController =
      StreamController<GitCheckoutBranchResultMessage>.broadcast();
  final _gitRevertFileResultController =
      StreamController<GitRevertFileResultMessage>.broadcast();
  final _gitRevertHunksResultController =
      StreamController<GitRevertHunksResultMessage>.broadcast();
  final _gitFetchResultController =
      StreamController<GitFetchResultMessage>.broadcast();
  final _gitPullResultController =
      StreamController<GitPullResultMessage>.broadcast();
  final _gitStatusResultController =
      StreamController<GitStatusResultMessage>.broadcast();
  final _gitRemoteStatusResultController =
      StreamController<GitRemoteStatusResultMessage>.broadcast();
  BridgeConnectionState _connectionState = BridgeConnectionState.disconnected;
  final List<ClientMessage> _messageQueue = [];
  final List<ClientMessage> _flushingMessageQueue = [];
  List<SessionInfo> _sessions = [];

  /// Sessions loaded through list pages and project-scoped merges. Pagination
  /// offsets are based on this list only.
  List<RecentSession> _recentSessions = [];

  /// Pinned sessions returned outside the loaded pages
  /// (`recent_sessions.pinnedSessions`), kept until the next first page.
  List<RecentSession> _pinnedRecentExtras = const [];

  /// What subscribers see: loaded sessions plus pinned extras not among them.
  List<RecentSession> _visibleRecentSessions = const [];
  List<RecentSessionRef> _pinnedRecentSessionRefs = const [];
  RecentSessionsMessage? _lastRecentSessionsMessage;
  List<GalleryImage> _galleryImages = [];
  List<String> _projectHistory = [];
  ProjectsMessage _projectsState = const ProjectsMessage(projects: []);
  List<String> _allowedDirs = [];
  List<String> _claudeModels = [];
  List<ClaudeModelOption> _claudeModelOptions = [];
  Map<String, List<String>> _claudeModelEfforts = {};
  List<String> _codexModels = [];
  Map<String, List<String>> _codexModelReasoningEfforts = {};
  Map<String, List<String>> _codexModelServiceTiers = {};
  Map<String, List<CodexSpeed>> _codexModelServiceTierMetadata = {};
  List<String> _codexProfiles = [];
  String? _defaultCodexProfile;
  bool _codexAutoReviewDisabled = false;
  String? _bridgeVersion;
  ProtocolCompatibility? _protocolCompatibility;
  Set<String> _protocolCapabilities = const {};
  String? _promptHistoryBridgeId;
  final Map<String, String> _knownBridgeIdsByTarget = {};
  UsageResultMessage? _lastUsageResult;
  final Set<String> _pendingDeliveryRefreshIds = {};
  int _deliveryRevision = 0;
  int _deliveryHandshakeEpoch = -1;
  ChatDisplayFilter _appliedPerformanceFilter = ChatDisplayFilter.all;
  Map<String, ChatDisplayFilter> _appliedSessionPerformanceFilters = const {};
  ChatDisplayFilter _performanceFilter = ChatDisplayFilter.all;
  Map<String, ChatDisplayFilter> _sessionPerformanceFilters = const {};
  final Map<String, int> _historyObservers = {};
  bool get supportsPerformanceMode =>
      _protocolCapabilities.contains('performance_mode_v1');
  bool get supportsPerformanceModeV2 =>
      _protocolCapabilities.contains('performance_mode_v2');

  /// Whether the connected Bridge reduces network traffic for [filter] without
  /// dropping categories the user chose to keep.
  bool supportsPerformanceDeliveryFor(ChatDisplayFilter filter) {
    if (!filter.isFiltered) return true;
    if (supportsPerformanceModeV2) return true;
    return supportsPerformanceMode && filter.canUseLegacyV1Bridge;
  }

  /// Multi-project, period, pinned-only and content search filters for
  /// `list_recent_sessions` (docs/recent-sessions-filters.md).
  bool get supportsRecentSessionFilters =>
      _protocolCapabilities.contains('recent_sessions_filters_v1');

  /// Emits when the Bridge announces `recent_sessions_filters_v1` after a
  /// filtered list request was built without it (reconnects), so the owner
  /// of the filters can request the list again.
  Stream<void> get recentSessionFiltersAvailable =>
      _recentFiltersAvailableController.stream;
  final _recentFiltersAvailableController = StreamController<void>.broadcast();
  bool _recentFiltersPendingCapabilities = false;

  /// The Antigravity CLI is installed on the Bridge machine. Without it no
  /// Antigravity UI is offered.
  bool get supportsAntigravity =>
      _protocolCapabilities.contains('antigravity_v1');

  /// The Bridge reports model families, thinking levels, the plan and context
  /// usage for Antigravity, and serves [requestAntigravityCatalog].
  bool get supportsAntigravityCatalog =>
      _protocolCapabilities.contains('antigravity_v2');

  /// The Bridge reads Antigravity's plan quota for [requestUsage]. Bridges
  /// 1.122.1 to 1.123.1 do not.
  bool get supportsAntigravityUsage =>
      _protocolCapabilities.contains('antigravity_usage_v1');

  /// What a new Antigravity session offers, as last reported by the Bridge.
  AntigravitySettings? get antigravityCatalog => _antigravityCatalog;
  AntigravitySettings? _antigravityCatalog;
  bool _antigravityCatalogRequested = false;

  /// Emits whenever [antigravityCatalog] is answered (also with an error).
  Stream<AntigravityCatalogMessage> get antigravityCatalogResults =>
      _antigravityCatalogController.stream;
  final _antigravityCatalogController =
      StreamController<AntigravityCatalogMessage>.broadcast();

  /// Asks the Bridge for the Antigravity catalog. It reads it without sending
  /// a prompt, and answers on [antigravityCatalogResults].
  void requestAntigravityCatalog() {
    if (!supportsAntigravityCatalog) return;
    send(ClientMessage.getAntigravityCatalog());
  }

  /// Emits [supportsAntigravity] when the Bridge announces a different value
  /// than before, or than the one the last list request was built with (the
  /// capability arrives after the first request, and the CLI can be installed
  /// while connected). Listeners rebuild gated UI and request the list again.
  Stream<bool> get antigravityAvailabilityChanged =>
      _antigravityAvailabilityController.stream;
  final _antigravityAvailabilityController = StreamController<bool>.broadcast();
  bool _antigravityAnnounced = false;

  /// [supportsAntigravity] when the last first list page was requested.
  bool? _antigravityAtLastListRequest;

  void retainSessionHistory(String sessionId) {
    _historyObservers.update(
      sessionId,
      (count) => count + 1,
      ifAbsent: () => 1,
    );
  }

  void releaseSessionHistory(String sessionId) {
    final count = _historyObservers[sessionId] ?? 0;
    if (count <= 1) {
      _historyObservers.remove(sessionId);
    } else {
      _historyObservers[sessionId] = count - 1;
    }
  }

  static const _legacyV1BridgeFilter = ChatDisplayFilter(
    tasks: false,
    thinking: true,
    subagents: false,
    codeEdits: false,
    otherTools: false,
    toolResults: false,
  );

  ChatDisplayFilter _effectiveBridgeFilter(
    ChatDisplayFilter filter, {
    required bool supportsV1,
    required bool supportsV2,
  }) {
    if (!filter.isFiltered) return ChatDisplayFilter.all;
    if (supportsV2) return filter;
    if (supportsV1 && filter.canUseLegacyV1Bridge) {
      return _legacyV1BridgeFilter;
    }
    return ChatDisplayFilter.all;
  }

  ClientMessage _deliveryCapabilities() => ClientMessage.clientCapabilities(
    deliveryRevision: ++_deliveryRevision,
    // Legacy v1 Bridges ignore `performanceFilter` and drop tasks/subagents/edits
    // when `performanceMode` is true. Only enable the legacy boolean when v1
    // won't strip anything the user wants to keep.
    performanceMode: _performanceFilter.canUseLegacyV1Bridge,
    sessionPerformanceModes: {
      for (final entry in _sessionPerformanceFilters.entries)
        entry.key: entry.value.canUseLegacyV1Bridge,
    },
    performanceFilter: _performanceFilter.toJson(),
    sessionPerformanceFilters: {
      for (final entry in _sessionPerformanceFilters.entries)
        entry.key: entry.value.toJson(),
    },
  );

  void configureDisplayFilters(
    ChatDisplayFilter defaultFilter,
    Map<String, ChatDisplayFilter> sessionFilters,
  ) {
    if (_performanceFilter == defaultFilter &&
        mapEquals(_sessionPerformanceFilters, sessionFilters)) {
      return;
    }
    _pendingDeliveryRefreshIds.addAll(
      {..._runtimeStore.sessionIds, ..._historyObservers.keys}.where(
        (id) =>
            (_sessionPerformanceFilters[id] ?? _performanceFilter) !=
            (sessionFilters[id] ?? defaultFilter),
      ),
    );
    _performanceFilter = defaultFilter;
    _sessionPerformanceFilters = Map.of(sessionFilters);
    if (_connectionState == BridgeConnectionState.connected) {
      send(_deliveryCapabilities());
    }
  }

  void configurePerformanceMode(bool enabled, Map<String, bool> sessions) {
    configureDisplayFilters(
      enabled ? ChatDisplayFilter.recommended : ChatDisplayFilter.all,
      {
        for (final entry in sessions.entries)
          entry.key: entry.value
              ? ChatDisplayFilter.recommended
              : ChatDisplayFilter.all,
      },
    );
  }

  void _applyDeliveryMode({required bool supported}) {
    final supportsV1 =
        supported && (supportsPerformanceMode || _protocolCapabilities.isEmpty);
    final supportsV2 = supported && supportsPerformanceModeV2;
    final effectiveDefault = _effectiveBridgeFilter(
      _performanceFilter,
      supportsV1: supportsV1,
      supportsV2: supportsV2,
    );
    final effectiveSessions = <String, ChatDisplayFilter>{
      for (final entry in _sessionPerformanceFilters.entries)
        entry.key: _effectiveBridgeFilter(
          entry.value,
          supportsV1: supportsV1,
          supportsV2: supportsV2,
        ),
    };
    final affected = {..._runtimeStore.sessionIds, ..._historyObservers.keys}
        .where(
          (id) =>
              (supported && _pendingDeliveryRefreshIds.contains(id)) ||
              (_appliedSessionPerformanceFilters[id] ??
                      _appliedPerformanceFilter) !=
                  (effectiveSessions[id] ?? effectiveDefault),
        )
        .toList();
    _pendingDeliveryRefreshIds.clear();
    _appliedPerformanceFilter = effectiveDefault;
    _appliedSessionPerformanceFilters = effectiveSessions;
    for (final id in affected) {
      _runtimeStore.clearHistory(id);
      _pendingHistoryDeltaSinceSeq.remove(id);
      // Reset and history use the same ordered stream, including buffered frames.
      _taggedMessageController.add((const SessionHistoryResetMessage(), id));
      if (_historyObservers.containsKey(id)) send(ClientMessage.getHistory(id));
    }
  }

  final SessionRuntimeStore _runtimeStore = SessionRuntimeStore();
  final Map<String, int> _pendingHistoryDeltaSinceSeq = {};
  final Map<String, ClientMessage> _inFlightPendingMessages = {};
  final Map<String, ClientMessage> _inFlightInputMessages = {};
  final Map<String, Timer> _inFlightPendingVisibilityTimers = {};
  final Set<String> _visibleInFlightPendingKeys = {};
  final Map<String, _DeliveryPendingInputState> _deliveryPendingInputs = {};
  final Map<String, Timer> _deliveryPendingVisibilityTimers = {};
  final Map<String, Completer<SessionLinkResolveResult>>
  _pendingSessionLinkResolutions = {};
  final Set<({String? sessionId, String toolUseId})>
  _inFlightNonReplayableToolActions = {};
  int _nextSessionLinkRequestId = 0;
  int _nextRecentSessionsRequestId = 0;
  final Map<String, _PendingRecentSessionsRequest>
  _pendingRecentSessionsRequests = {};
  final Map<String, String> _latestRecentSessionsRequestIds = {};
  int _nextGalleryRequestId = 0;
  final Map<String, _PendingGalleryRequest> _pendingGalleryRequestsById = {};
  final Map<String, _PendingGalleryRequest> _pendingGalleryRequestsByScope = {};
  final Map<String, Map<String, int>> _projectResponseConsumers = {};
  int _nextProjectRequestId = 0;
  final Map<String, Set<String>> _respondedToolUseIds = {};
  List<OfflinePendingAction> _offlinePendingActions = const [];

  String createProjectRequestId(String family) =>
      '$family-${++_nextProjectRequestId}';

  bool get supportsProjectRequestCorrelation =>
      _protocolCapabilities.contains('project_request_correlation_v1');

  bool get supportsSessionContext =>
      _protocolCapabilities.contains('session_context_v1');

  /// Bridge accepts `input.delivery` and keeps a steer/queue slot for every
  /// provider (not only Codex).
  bool get supportsInputDelivery =>
      _protocolCapabilities.contains('input_delivery_v1');

  /// Drop cached history for [sessionId], let its chat clear the view
  /// ([ConversationRewoundMessage]), then refetch the history. Used after the
  /// conversation was rewound in place.
  void reloadSessionHistory(String sessionId) {
    _runtimeStore.clearHistory(sessionId);
    _pendingHistoryDeltaSinceSeq.remove(sessionId);
    _taggedMessageController.add((
      const ConversationRewoundMessage(),
      sessionId,
    ));
    if (_historyObservers.containsKey(sessionId)) {
      send(ClientMessage.getHistory(sessionId));
    }
  }

  /// Bridge rewinds conversations in place and accepts `edit_message`.
  bool get supportsMessageEdit =>
      _protocolCapabilities.contains('message_edit_v1');

  /// Bridge forks Claude sessions from an assistant message UUID.
  bool get supportsClaudeFork =>
      _protocolCapabilities.contains('claude_fork_v1');

  /// Bridge hands a session over to another provider (`handoff_session`).
  bool get supportsSessionHandoff =>
      _protocolCapabilities.contains('session_handoff_v1');

  /// Whether the Bridge lets its agent sessions message each other, so a
  /// session can be named in a prompt (docs/session-messaging.md).
  bool get supportsSessionMessaging =>
      _protocolCapabilities.contains('session_messaging_v1');

  /// Bridge stores shared state (`get_shared_state` and friends).
  bool get supportsSharedState =>
      _protocolCapabilities.contains('shared_state_v1');

  /// Bridge accepts `set_claude_settings` and publishes `claude_settings`.
  bool get supportsClaudeSessionSettings =>
      _protocolCapabilities.contains('claude_session_settings_v1');

  String? projectRequestIdForWire(String requestId) =>
      supportsProjectRequestCorrelation ? requestId : null;

  static const _projectCorrelationMessageTypes = <String>{
    'get_diff',
    'get_diff_image',
    'list_files',
    'get_file_content',
    'list_worktrees',
    'remove_worktree',
    'take_screenshot',
    'git_stage',
    'git_unstage',
    'git_unstage_hunks',
    'git_commit',
    'git_push',
    'git_branches',
    'git_create_branch',
    'git_checkout_branch',
    'git_revert_file',
    'git_revert_hunks',
    'git_fetch',
    'git_pull',
    'git_status',
    'git_remote_status',
  };

  ClientMessage _messageForCurrentProtocol(ClientMessage message) {
    if (supportsProjectRequestCorrelation ||
        !_projectCorrelationMessageTypes.contains(message.type)) {
      return message;
    }
    final json = jsonDecode(message.toJson()) as Map<String, dynamic>;
    if (!json.containsKey('requestId')) return message;
    json.remove('requestId');
    return ClientMessage.raw(
      json,
      originBridgeInstanceId: message.originBridgeInstanceId,
    );
  }

  void registerProjectResponseConsumer(String family, String consumerId) {
    final consumers = _projectResponseConsumers[family] ??= <String, int>{};
    consumers[consumerId] = (consumers[consumerId] ?? 0) + 1;
  }

  void unregisterProjectResponseConsumer(
    String family,
    String consumerId, {
    bool all = false,
  }) {
    final consumers = _projectResponseConsumers[family];
    final count = consumers?[consumerId];
    if (count != null) {
      if (all || count <= 1) {
        consumers!.remove(consumerId);
      } else {
        consumers![consumerId] = count - 1;
      }
    }
    if (consumers?.isEmpty ?? false) {
      _projectResponseConsumers.remove(family);
    }
  }

  bool canAcceptLegacyProjectResponse(String family, String consumerId) {
    final consumers = _projectResponseConsumers[family];
    return consumers != null &&
        consumers.length == 1 &&
        consumers.containsKey(consumerId);
  }

  // Diff image cache: survives screen navigation, cleared on session stop.
  // Key: "$projectPath\n$filePath"
  final _diffImageCache = <String, DiffImageCacheEntry>{};

  // Pagination & filter state
  bool _recentSessionsHasMore = false;
  bool _appendMode = false;
  String? _currentProjectFilter;
  String? _currentProvider;
  bool? _currentNamedOnly;
  String? _currentSearchQuery;
  RecentSessionsExtraFilters _currentExtraFilters =
      RecentSessionsExtraFilters.none;

  // Auto-reconnect
  String? _lastUrl;
  int _connectionEpoch = 0;
  Timer? _reconnectTimer;
  int _reconnectAttempt = 0;
  static const _maxReconnectDelay = 30;

  /// How old a handshake must be before [ensureConnected] treats it as stuck
  /// and replaces it. Younger attempts are left alone so several screens
  /// reacting to the same resume do not restart each other's attempt.
  final Duration staleConnectAttemptAge;
  DateTime? _connectAttemptStartedAt;
  bool _intentionalDisconnect = false;
  BridgeAuthRejection? _authRejection;
  bool _disposed = false;
  DateTime? _legacyFileDownloadResponseDeadline;
  DateTime? _legacyFileUploadResponseDeadline;

  @override
  Stream<ServerMessage> get messages => _messageController.stream;
  @override
  Stream<BridgeConnectionState> get connectionStatus =>
      _connectionController.stream;

  /// Non-null while the Bridge rejects this app's API key (close code 4001).
  /// Automatic reconnects stay paused until a new [connect] call.
  BridgeAuthRejection? get authRejection => _authRejection;
  Stream<BridgeAuthRejection?> get authRejectionStream =>
      _authRejectionController.stream;

  void _setAuthRejection(BridgeAuthRejection? rejection) {
    if (_authRejection == rejection) return;
    _authRejection = rejection;
    _authRejectionController.add(rejection);
  }

  @override
  Stream<List<SessionInfo>> get sessionList => _sessionListController.stream;
  @override
  Stream<String> get stoppedSessions => _sessionStoppedController.stream;
  Stream<List<RecentSession>> get recentSessionsStream =>
      _recentSessionsController.stream;
  Stream<List<GalleryImage>> get galleryStream => _galleryController.stream;

  Stream<List<GalleryImage>> galleryStreamFor({
    String? projectPath,
    String? sessionId,
  }) {
    if (projectPath == null && sessionId == null) return galleryStream;
    return _galleryScopeState(
      projectPath: projectPath,
      sessionId: sessionId,
    ).controller.stream;
  }

  Stream<List<String>> get projectHistoryStream =>
      _projectHistoryController.stream;
  Stream<ProjectsMessage> get projectsStream => _projectsController.stream;
  Stream<bool> get codexAutoReviewPolicyStream =>
      _codexAutoReviewPolicyController.stream;
  @override
  Stream<List<String>> get fileList => _fileListController.stream;
  Stream<FileListMessage> get fileListMessages =>
      _fileListMessageController.stream;
  Stream<FileListMessage> fileListMessagesForProject(String projectPath) =>
      _fileListScopeState(projectPath).controller.stream;
  List<String> fileListForProject(String projectPath) =>
      _fileListScopeStates[projectPath]?.message.files ?? const [];
  Set<String> ignoredFilesForProject(String projectPath) =>
      _fileListScopeStates[projectPath]?.message.ignoredFiles ?? const {};
  Map<String, int> fileModificationTimesForProject(String projectPath) =>
      _fileListScopeStates[projectPath]?.message.modifiedAt ?? const {};
  Stream<FileContentMessage> get fileContent => _fileContentController.stream;
  Stream<DiffResultMessage> get diffResults => _diffResultController.stream;
  Stream<DiffImageResultMessage> get diffImageResults =>
      _diffImageResultController.stream;
  Stream<WorktreeListMessage> get worktreeList =>
      _worktreeListController.stream;
  Stream<List<WindowInfo>> get windowList => _windowListController.stream;
  Stream<ScreenshotResultMessage> get screenshotResults =>
      _screenshotResultController.stream;
  Stream<List<OfflinePendingAction>> get offlinePendingActionsStream =>
      _offlinePendingActionsController.stream;
  Stream<DebugBundleMessage> get debugBundles => _debugBundleController.stream;
  Stream<UsageResultMessage> get usageResults => _usageController.stream;
  Stream<RecordingListMessage> get recordingList =>
      _recordingListController.stream;
  Stream<RecordingContentMessage> get recordingContent =>
      _recordingContentController.stream;
  Stream<PromptHistoryBackupResultMessage> get backupResults =>
      _backupResultController.stream;
  Stream<PromptHistoryRestoreResultMessage> get restoreResults =>
      _restoreResultController.stream;
  Stream<PromptHistoryBackupInfoMessage> get backupInfo =>
      _backupInfoController.stream;
  Stream<PromptHistorySyncResultMessage> get promptHistorySyncResults =>
      _promptHistorySyncController.stream;
  Stream<PromptHistoryMutationResultMessage> get promptHistoryMutationResults =>
      _promptHistoryMutationController.stream;
  Stream<PromptHistoryStatusMessage> get promptHistoryStatus =>
      _promptHistoryStatusController.stream;
  // Git Operations
  Stream<GitStageResultMessage> get gitStageResults =>
      _gitStageResultController.stream;
  Stream<GitUnstageResultMessage> get gitUnstageResults =>
      _gitUnstageResultController.stream;
  Stream<GitUnstageHunksResultMessage> get gitUnstageHunksResults =>
      _gitUnstageHunksResultController.stream;
  Stream<GitCommitResultMessage> get gitCommitResults =>
      _gitCommitResultController.stream;
  Stream<GitPushResultMessage> get gitPushResults =>
      _gitPushResultController.stream;
  Stream<GitBranchesResultMessage> get gitBranchesResults =>
      _gitBranchesResultController.stream;
  Stream<GitCreateBranchResultMessage> get gitCreateBranchResults =>
      _gitCreateBranchResultController.stream;
  Stream<GitCheckoutBranchResultMessage> get gitCheckoutBranchResults =>
      _gitCheckoutBranchResultController.stream;
  Stream<GitRevertFileResultMessage> get gitRevertFileResults =>
      _gitRevertFileResultController.stream;
  Stream<GitRevertHunksResultMessage> get gitRevertHunksResults =>
      _gitRevertHunksResultController.stream;
  Stream<GitFetchResultMessage> get gitFetchResults =>
      _gitFetchResultController.stream;
  Stream<GitPullResultMessage> get gitPullResults =>
      _gitPullResultController.stream;
  Stream<GitStatusResultMessage> get gitStatusResults =>
      _gitStatusResultController.stream;
  Stream<GitRemoteStatusResultMessage> get gitRemoteStatusResults =>
      _gitRemoteStatusResultController.stream;
  BridgeConnectionState get currentBridgeConnectionState => _connectionState;
  @override
  bool get isConnected => _connectionState == BridgeConnectionState.connected;
  List<SessionInfo> get sessions => _sessions;
  List<RecentSession> get recentSessions => _visibleRecentSessions;

  /// Whether [session] is only visible because it is pinned (not part of the
  /// loaded pages), so it must not count toward pagination offsets.
  bool isPinnedRecentExtra(RecentSession session) {
    if (_pinnedRecentExtras.isEmpty) return false;
    final ref = recentSessionRefOf(session);
    return _pinnedRecentExtras.any((s) => recentSessionRefOf(s) == ref) &&
        !_recentSessions.any((s) => recentSessionRefOf(s) == ref);
  }

  final _sharedStateController = StreamController<ServerMessage>.broadcast();
  final _sharedStateReadyController = StreamController<bool>.broadcast();
  int _sharedStateReadyEpoch = -1;

  /// `shared_state`, `shared_state_changed` and `shared_state_seeded`.
  Stream<ServerMessage> get sharedStateMessages =>
      _sharedStateController.stream;

  /// Fires once per connection when the Bridge announced its capabilities;
  /// the value tells whether it stores shared state.
  Stream<bool> get sharedStateReady => _sharedStateReadyController.stream;

  final _pinsController = StreamController<PinsMessage>.broadcast();

  /// Pins stored on the Bridge: the answer to [requestPins] and every later
  /// change made by any client. Silent on a Bridge without shared pins.
  Stream<PinsMessage> get pinsStream => _pinsController.stream;

  /// Asks for the Bridge's pins, offering this device's own as the seed.
  void requestPins({
    List<PinnedSessionEntry> seedSessions = const [],
    List<String> seedProjects = const [],
  }) {
    send(
      ClientMessage.getPins(
        seedSessions: seedSessions,
        seedProjects: seedProjects,
      ),
    );
  }

  void setSessionPin(PinnedSessionEntry pin, {required bool pinned}) {
    send(
      ClientMessage.setSessionPin(
        provider: pin.provider,
        sessionId: pin.sessionId,
        projectPath: pin.projectPath,
        pinned: pinned,
      ),
    );
  }

  void setProjectPin(String projectPath, {required bool pinned}) {
    send(ClientMessage.setProjectPin(projectPath: projectPath, pinned: pinned));
  }

  /// Pinned provider sessions to request with first list pages so they stay
  /// visible regardless of pagination.
  ///
  /// Unpinned extras are dropped on the next publish rather than immediately:
  /// emitting here would replay the last response through subscribers (e.g.
  /// resetting expanded project groups) for a purely local change.
  void setPinnedRecentSessions(Iterable<RecentSessionRef> pins) {
    final next = pins.toSet().toList()
      ..sort(
        (a, b) => a.provider == b.provider
            ? a.sessionId.compareTo(b.sessionId)
            : a.provider.compareTo(b.provider),
      );
    _pinnedRecentSessionRefs = List.unmodifiable(next);
  }

  void _publishRecentSessions() {
    if (_pinnedRecentExtras.isNotEmpty) {
      final pinned = _pinnedRecentSessionRefs.toSet();
      _pinnedRecentExtras = _pinnedRecentExtras
          .where((session) => pinned.contains(recentSessionRefOf(session)))
          .toList();
    }
    if (_pinnedRecentExtras.isEmpty) {
      _visibleRecentSessions = _recentSessions;
    } else {
      final loaded = _recentSessions.map(recentSessionRefOf).toSet();
      _visibleRecentSessions = [
        ..._recentSessions,
        for (final session in _pinnedRecentExtras)
          if (loaded.add(recentSessionRefOf(session))) session,
      ];
    }
    _recentSessionsController.add(_visibleRecentSessions);
  }

  bool get recentSessionsHasMore => _recentSessionsHasMore;
  RecentSessionsMessage? get lastRecentSessionsMessage =>
      _lastRecentSessionsMessage;
  String? get currentProjectFilter => _currentProjectFilter;
  List<GalleryImage> get galleryImages => _galleryImages;
  List<GalleryImage> galleryImagesFor({
    String? projectPath,
    String? sessionId,
  }) {
    if (projectPath == null && sessionId == null) return _galleryImages;
    return _galleryScopeStates[galleryScopeKey(
              projectPath: projectPath,
              sessionId: sessionId,
            )]
            ?.images ??
        const [];
  }

  List<String> get projectHistory => _projectHistory;
  ProjectsMessage get projectsState => _projectsState;
  List<String> get allowedDirs => _allowedDirs;
  List<String> get claudeModels => _claudeModels;
  List<ClaudeModelOption> get claudeModelOptions => _claudeModelOptions;
  Map<String, List<String>> get claudeModelEfforts => _claudeModelEfforts;
  List<String> get codexModels => _codexModels;
  Map<String, List<String>> get codexModelReasoningEfforts =>
      _codexModelReasoningEfforts;
  Map<String, List<String>> get codexModelServiceTiers =>
      _codexModelServiceTiers;
  Map<String, List<CodexSpeed>> get codexModelServiceTierMetadata =>
      _codexModelServiceTierMetadata;
  bool get supportsCodexServiceTiers =>
      _protocolCapabilities.contains('codex_service_tiers_v1');
  List<String> get codexProfiles => _codexProfiles;
  String? get defaultCodexProfile => _defaultCodexProfile;
  bool get codexAutoReviewDisabled => _codexAutoReviewDisabled;
  String? get bridgeVersion => _bridgeVersion;
  ProtocolCompatibility? get protocolCompatibility => _protocolCompatibility;
  String? get promptHistoryBridgeId => _promptHistoryBridgeId;
  UsageResultMessage? get lastUsageResult => _lastUsageResult;
  List<OfflinePendingAction> get offlinePendingActions =>
      _offlinePendingActions;

  BridgeService({
    this.recentSessionsRequestTimeout = const Duration(seconds: 10),
    this.galleryRequestTimeout = const Duration(seconds: 10),
    this.legacyWorktreeRemoveRequestTimeout = const Duration(seconds: 10),
    this.staleConnectAttemptAge = const Duration(seconds: 2),
    WebSocketChannel Function(Uri uri)? channelFactory,
  }) : _channelFactory = channelFactory ?? WebSocketChannel.connect {
    unawaited(_ensureOfflineQueueRestored());
  }

  /// The last WebSocket URL used for connection (or reconnection).
  String? get lastUrl => _lastUrl;

  void _rememberPromptHistoryBridgeId(String? value) {
    if (value == null || value.isEmpty) return;
    _promptHistoryBridgeId = value;
    final target = _currentBridgeTarget;
    if (target != null) _knownBridgeIdsByTarget[target] = value;
    _bindUnscopedQueuedInputs(value);
    _flushMessageQueue();
  }

  String? get _currentBridgeTarget {
    final url = _lastUrl;
    return url == null ? null : bridgeTargetKey(Uri.parse(url));
  }

  // Older Bridges do not announce an instance ID. Restrict their retries to
  // the same endpoint, and upgrade that scope only when it announces an ID.
  String? get _inputBridgeIdentity {
    final target = _currentBridgeTarget;
    if (target == null) return null;
    return _promptHistoryBridgeId ??
        _knownBridgeIdsByTarget[target] ??
        'legacy-endpoint:$target';
  }

  void _bindUnscopedQueuedInputs(String bridgeInstanceId) {
    final legacyIdentity = 'legacy-endpoint:$_currentBridgeTarget';
    bool needsBinding(ClientMessage message) =>
        message.originBridgeInstanceId != bridgeInstanceId &&
        (message.originBridgeInstanceId == null ||
            message.originBridgeInstanceId == legacyIdentity);
    for (var index = 0; index < _messageQueue.length; index++) {
      final message = _messageQueue[index];
      if (message.type == 'input' && needsBinding(message)) {
        _messageQueue[index] = message.withOriginBridgeInstanceId(
          bridgeInstanceId,
        );
      }
    }
    // Keep active flush snapshots stable across identity notifications. They
    // are upgraded by _scopeInputToBridge immediately before the socket write.
    unawaited(_persistOfflinePendingMessages());
  }

  QueuedInputItem? deliveryPendingInputForSession(
    String sessionId, {
    bool includeHidden = false,
  }) {
    final pending = _deliveryPendingInputs[sessionId];
    if (pending == null || (!includeHidden && !pending.visible)) return null;
    return pending.item;
  }

  Future<List<ClientMessage>> pendingInputMessagesForSession(
    String sessionId,
  ) async {
    await _ensureOfflineQueueRestored();
    final pendingById = <String, ClientMessage>{};
    for (final message in [
      ..._messageQueue,
      ..._flushingMessageQueue,
      ..._inFlightInputMessages.values,
    ]) {
      if (message.type != 'input') continue;
      final json = jsonDecode(message.toJson()) as Map<String, dynamic>;
      if (json['sessionId'] != sessionId) continue;
      final clientMessageId = json['clientMessageId'] as String?;
      final key = clientMessageId ?? message.toJson();
      pendingById[key] = message;
    }
    return List.unmodifiable(pendingById.values);
  }

  void setDeliveryPendingInput(
    String sessionId,
    QueuedInputItem item, {
    Duration visibleAfter = Duration.zero,
  }) {
    _deliveryPendingVisibilityTimers.remove(sessionId)?.cancel();
    _deliveryPendingInputs[sessionId] = _DeliveryPendingInputState(item);
    if (visibleAfter == Duration.zero || visibleAfter.isNegative) {
      showDeliveryPendingInput(sessionId, itemId: item.itemId);
      return;
    }
    _deliveryPendingVisibilityTimers[sessionId] = Timer(visibleAfter, () {
      _deliveryPendingVisibilityTimers.remove(sessionId);
      showDeliveryPendingInput(sessionId, itemId: item.itemId);
    });
  }

  void showDeliveryPendingInput(String sessionId, {required String itemId}) {
    final pending = _deliveryPendingInputs[sessionId];
    if (pending == null || pending.item.itemId != itemId) return;
    if (pending.visible) return;
    pending.visible = true;
    _patchSessionQueuedInput(sessionId, pending.item);
  }

  void clearDeliveryPendingInput(String sessionId, {String? itemId}) {
    final pending = _deliveryPendingInputs[sessionId];
    if (pending == null) return;
    if (itemId != null && pending.item.itemId != itemId) return;
    _deliveryPendingVisibilityTimers.remove(sessionId)?.cancel();
    _deliveryPendingInputs.remove(sessionId);
    final idx = _sessions.indexWhere((session) => session.id == sessionId);
    if (idx < 0) return;
    if (_sessions[idx].queuedInput?.itemId == pending.item.itemId) {
      _patchSessionQueuedInput(sessionId, null);
    }
  }

  /// Derive HTTP base URL from the WebSocket URL.
  /// Example: ws://host:8765/path?query=1 -> http://host:8765
  @override
  String? get httpBaseUrl {
    final url = _lastUrl;
    if (url == null) return null;
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    final scheme = uri.scheme == 'wss' ? 'https' : 'http';
    return formatUriOrigin(
      scheme: scheme,
      host: uri.host,
      port: uri.hasPort ? uri.port : null,
    );
  }

  /// `Authorization` header carrying the API key of the current connection,
  /// for Bridge HTTP endpoints that will require it. A header (not a `?token=`
  /// query) is used because older Bridges match these routes on the raw URL
  /// and would 404 on an added query; they ignore unknown headers.
  Map<String, String> get bridgeAuthHeaders {
    final token = _currentApiToken;
    return token == null ? const {} : {'Authorization': 'Bearer $token'};
  }

  String? get _currentApiToken {
    final url = _lastUrl;
    if (url == null) return null;
    final token = Uri.tryParse(url)?.queryParameters['token'];
    return token == null || token.isEmpty ? null : token;
  }

  static const _prefKeyUrl = 'bridge_url';
  static const _prefKeyApiKey = 'bridge_api_key';
  static const _prefKeyOfflinePendingMessages =
      'bridge_offline_pending_messages_v1';
  static const _offlineOriginBridgeField = '_ccpocketOriginBridgeInstanceId';
  static const _inFlightPendingVisibilityDelay = Duration(milliseconds: 600);
  final Duration recentSessionsRequestTimeout;
  final Duration galleryRequestTimeout;
  final Duration legacyWorktreeRemoveRequestTimeout;

  /// Opens the Bridge socket. Tests inject an in-memory channel here so the
  /// real service logic runs against a fixture Bridge.
  final WebSocketChannel Function(Uri uri) _channelFactory;

  Future<void>? _offlineQueueRestore;
  Future<void> _offlinePendingPersistence = Future<void>.value();
  int _offlineQueueGeneration = 0;

  void _setBridgeConnectionState(BridgeConnectionState state) {
    _connectionState = state;
    _connectionController.add(state);
  }

  void connect(String url) {
    if (_disposed) return;
    final previousUrl = _lastUrl;
    final isBridgeSwitch =
        previousUrl != null && !sameBridgeTarget(previousUrl, url);
    final isReplacingSocket = _channel != null;
    _connectionEpoch++;
    _protocolCapabilities = const {};
    _protocolCompatibility = null;
    _legacyWorktreeRemoveFamilyQuarantined = false;
    final epoch = _connectionEpoch;
    _intentionalDisconnect = false;
    _setAuthRejection(null);
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    if (isReplacingSocket) {
      // Requests tied to the old socket cannot complete after its callbacks
      // become stale.
      _requeueInFlightInputMessages();
      _requeueInFlightPendingMessages();
      _clearTransportScopedRequestState();
    }
    _channelSub?.cancel();
    _channelSub = null;
    _channel?.sink.close();
    _channel = null;
    _lastUsageResult = null;
    _antigravityCatalog = null;
    _antigravityCatalogRequested = false;
    _promptHistoryBridgeId = null;
    if (isBridgeSwitch) {
      _clearBridgeScopedState(
        clearOfflineQueue: true,
        preserveQueuedInputs: true,
      );
    }
    _lastUrl = url;
    _connectAttemptStartedAt = DateTime.now();

    _setBridgeConnectionState(BridgeConnectionState.connecting);
    try {
      final channel = _channelFactory(Uri.parse(url));
      _channel = channel;
      _channelSub = channel.stream.listen(
        (data) {
          if (epoch != _connectionEpoch) return;
          try {
            final json = jsonDecode(data as String) as Map<String, dynamic>;
            ProtocolCompatibility? announcedCompatibility;
            if (json['type'] == 'session_list') {
              if (_deliveryHandshakeEpoch != epoch) {
                channel.sink.add(_deliveryCapabilities().toJson());
                _deliveryHandshakeEpoch = epoch;
              }
              announcedCompatibility = ProtocolCompatibility.fromBridgeJson(
                json,
              );
              if (!announcedCompatibility.isCompatible) {
                _rejectIncompatibleBridgeProtocol(announcedCompatibility);
                return;
              }
            }
            if (json['type'] == 'error' &&
                json['errorCode'] == 'incompatible_protocol') {
              _rejectIncompatibleBridgeProtocol(
                ProtocolCompatibility.fromBridgeRejectionJson(json),
                bridgeMessage: json['message'] is String
                    ? json['message'] as String
                    : 'Bridge rejected the App protocol declaration.',
              );
              return;
            }
            final sessionId = json['sessionId'] as String?;
            if (json['type'] == 'performance_mode_state') {
              if (json['deliveryRevision'] == _deliveryRevision) {
                _applyDeliveryMode(supported: true);
              }
              return;
            }
            final msg = ServerMessage.fromJson(json);
            _clearDeliveredNonReplayableToolAction(msg, sessionId: sessionId);
            if (sessionId != null && msg is HistoryDeltaMessage) {
              _handleHistoryDelta(sessionId, msg);
              return;
            }
            if (sessionId != null && msg is HistorySnapshotMessage) {
              _handleHistorySnapshot(sessionId, msg);
              return;
            }
            if (sessionId != null && msg is ConversationRewoundMessage) {
              reloadSessionHistory(sessionId);
              return;
            }
            if (sessionId != null) {
              _cacheAcceptedInFlightInput(msg, sessionId: sessionId);
              _runtimeStore.applyServerMessage(
                sessionId,
                msg,
                historySeq:
                    readHistorySeq(json['historySeq']) ??
                    (msg is InputAckMessage ? msg.acceptedSeq : null),
              );
            }
            _clearDeliveredDeliveryPendingInput(msg, sessionId: sessionId);
            _clearDeliveredInFlightInput(msg, sessionId: sessionId);
            if (msg is ErrorMessage &&
                msg.errorCode == 'recent_sessions_failed' &&
                !_acceptRecentSessionsFailure(msg)) {
              return;
            }
            switch (msg) {
              case SessionListMessage(
                :final sessions,
                :final allowedDirs,
                :final claudeModels,
                :final claudeModelOptions,
                :final claudeModelEfforts,
                :final codexModels,
                :final codexModelReasoningEfforts,
                :final codexModelServiceTiers,
                :final codexModelServiceTierMetadata,
                :final codexProfiles,
                :final defaultCodexProfile,
                :final codexAutoReviewDisabled,
                :final bridgeVersion,
                :final bridgeInstanceId,
                :final protocolCapabilities,
              ):
                final compatibility = announcedCompatibility!;
                _protocolCompatibility = compatibility;
                _rememberPromptHistoryBridgeId(bridgeInstanceId);
                _sessions = _applyLocalDeliveryPendingInputs(sessions);
                _clearPendingStartActionsForSessions(_sessions);
                _publishSessionList();
                _allowedDirs = allowedDirs;
                _claudeModels = claudeModels;
                _claudeModelOptions = claudeModelOptions;
                _claudeModelEfforts = claudeModelEfforts;
                _codexModels = codexModels;
                _codexModelReasoningEfforts = codexModelReasoningEfforts;
                _codexModelServiceTiers = codexModelServiceTiers;
                _codexModelServiceTierMetadata = codexModelServiceTierMetadata;
                _codexProfiles = codexProfiles;
                _defaultCodexProfile = defaultCodexProfile;
                _codexAutoReviewDisabled = codexAutoReviewDisabled;
                _codexAutoReviewPolicyController.add(codexAutoReviewDisabled);
                _bridgeVersion = bridgeVersion;
                _protocolCapabilities = protocolCapabilities;
                if (_recentFiltersPendingCapabilities &&
                    supportsRecentSessionFilters) {
                  _recentFiltersPendingCapabilities = false;
                  _recentFiltersAvailableController.add(null);
                }
                final antigravity = supportsAntigravity;
                if (antigravity != _antigravityAnnounced ||
                    (_antigravityAtLastListRequest != null &&
                        _antigravityAtLastListRequest != antigravity)) {
                  _antigravityAnnounced = antigravity;
                  _antigravityAtLastListRequest = null;
                  _antigravityAvailabilityController.add(antigravity);
                }
                // Ask ahead of the new-session sheet: the Bridge needs a few
                // seconds to read the catalog the first time.
                if (_antigravityCatalog == null &&
                    !_antigravityCatalogRequested &&
                    supportsAntigravityCatalog) {
                  _antigravityCatalogRequested = true;
                  requestAntigravityCatalog();
                }
                if (!supportsPerformanceMode) {
                  _applyDeliveryMode(supported: false);
                }
                _flushMessageQueue();
                if (_sharedStateReadyEpoch != _connectionEpoch) {
                  _sharedStateReadyEpoch = _connectionEpoch;
                  _sharedStateReadyController.add(supportsSharedState);
                }
                _dispatchNextLegacyFileListRequest();
                _dispatchNextLegacyWorktreeListRequest();
                _dispatchNextLegacyWorktreeRemoveRequest();
              case SessionContextMessage(:final context):
                final effectiveContext = _applyLocalDeliveryPendingInputs([
                  context,
                ]).single;
                final effectiveMessage = SessionContextMessage(
                  sessionId: msg.sessionId,
                  context: effectiveContext,
                );
                final index = _sessions.indexWhere(
                  (session) => session.id == effectiveContext.id,
                );
                _sessions = List.of(_sessions);
                if (index < 0) {
                  _sessions.add(effectiveContext);
                } else {
                  _sessions[index] = effectiveContext;
                }
                _publishSessionList();
                _taggedMessageController.add((effectiveMessage, sessionId));
                _messageController.add(effectiveMessage);
              case RecentSessionsMessage(:final sessions, :final hasMore):
                if (!_acceptRecentSessionsResponse(msg)) return;
                _lastRecentSessionsMessage = msg;
                final isProjectMerge =
                    msg.requestScope == 'project' &&
                    recentSessionsFilterKey(
                          projectPath: msg.projectPath,
                          projectId: msg.projectId,
                          workspaceKind: msg.workspaceKind,
                        ) !=
                        null;
                if (isProjectMerge) {
                  _recentSessions = mergeRecentSessions(
                    _recentSessions,
                    sessions,
                  );
                } else {
                  _recentSessionsHasMore = hasMore;
                  final shouldAppend = msg.offset != null
                      ? msg.offset! > 0
                      : _appendMode;
                  if (shouldAppend) {
                    _recentSessions = mergeRecentSessions(
                      _recentSessions,
                      sessions,
                    );
                  } else {
                    _recentSessions = sessions;
                    _pinnedRecentExtras = msg.pinnedSessions ?? const [];
                  }
                  _appendMode = false;
                }
                _publishRecentSessions();
              case PastHistoryMessage():
                _taggedMessageController.add((msg, sessionId));
                _messageController.add(msg);
              case GalleryListMessage():
                if (!_acceptGalleryResponse(msg)) return;
              case GalleryNewImageMessage(:final image):
                _applyGalleryNewImage(image);
              case FileContentMessage():
                _fileContentController.add(msg);
              case FileListMessage():
                final accepted = _acceptFileListResponse(msg);
                if (accepted == null) return;
                _fileListController.add(accepted.files);
                _fileListMessageController.add(accepted);
                final projectPath = accepted.projectPath;
                if (projectPath != null) {
                  final state = _fileListScopeState(projectPath);
                  state.message = accepted;
                  state.controller.add(accepted);
                }
              case ProjectHistoryMessage(:final projects):
                _projectHistory = projects;
                _projectHistoryController.add(projects);
              case ProjectsMessage():
                _projectsState = msg;
                _projectsController.add(msg);
              case DiffResultMessage():
                _diffResultController.add(msg);
              case DiffImageResultMessage():
                _diffImageResultController.add(msg);
              case WorktreeListMessage():
                final accepted = _acceptWorktreeListResponse(msg);
                if (accepted != null) _worktreeListController.add(accepted);
              case WindowListMessage(:final windows):
                _windowListController.add(windows);
              case ScreenshotResultMessage():
                _screenshotResultController.add(msg);
              case DebugBundleMessage():
                _debugBundleController.add(msg);
              case UsageResultMessage():
                _lastUsageResult = msg;
                _usageController.add(msg);
              case AntigravityCatalogMessage(:final catalog):
                if (catalog != null) _antigravityCatalog = catalog;
                _antigravityCatalogController.add(msg);
              case RecordingListMessage():
                _recordingListController.add(msg);
              case RecordingContentMessage():
                _recordingContentController.add(msg);
              case PromptHistoryBackupResultMessage():
                _backupResultController.add(msg);
              case PromptHistoryRestoreResultMessage():
                _restoreResultController.add(msg);
              case PromptHistoryBackupInfoMessage():
                _backupInfoController.add(msg);
              case PromptHistorySyncResultMessage():
                _rememberPromptHistoryBridgeId(msg.bridgeInstanceId);
                _promptHistorySyncController.add(msg);
              case PromptHistoryMutationResultMessage():
                _rememberPromptHistoryBridgeId(msg.bridgeInstanceId);
                _promptHistoryMutationController.add(msg);
              case PinsMessage():
                _pinsController.add(msg);
              case SharedStateMessage() ||
                  SharedStateChangedMessage() ||
                  SharedStateSeededMessage():
                _sharedStateController.add(msg);
              case PromptHistoryStatusMessage():
                _rememberPromptHistoryBridgeId(msg.bridgeInstanceId);
                _promptHistoryStatusController.add(msg);
              // Git Operations
              case GitStageResultMessage():
                _gitStageResultController.add(msg);
              case GitUnstageResultMessage():
                _gitUnstageResultController.add(msg);
              case GitUnstageHunksResultMessage():
                _gitUnstageHunksResultController.add(msg);
              case GitCommitResultMessage():
                _gitCommitResultController.add(msg);
              case GitPushResultMessage():
                _gitPushResultController.add(msg);
              case GitBranchesResultMessage():
                _gitBranchesResultController.add(msg);
              case GitCreateBranchResultMessage():
                _gitCreateBranchResultController.add(msg);
              case GitCheckoutBranchResultMessage():
                _gitCheckoutBranchResultController.add(msg);
              case GitRevertFileResultMessage():
                _gitRevertFileResultController.add(msg);
              case GitRevertHunksResultMessage():
                _gitRevertHunksResultController.add(msg);
              case GitFetchResultMessage():
                _gitFetchResultController.add(msg);
              case GitPullResultMessage():
                _gitPullResultController.add(msg);
              case GitStatusResultMessage():
                _gitStatusResultController.add(msg);
              case GitRemoteStatusResultMessage():
                _gitRemoteStatusResultController.add(msg);
              case ArchiveResultMessage(:final success):
                if (success) {
                  // Refresh the recent sessions list to reflect the archived session
                  requestRecentSessions();
                }
              case WorktreeRemovedMessage():
                final accepted = _acceptWorktreeRemovedResponse(msg);
                if (accepted != null) _messageController.add(accepted);
              case BackgroundTasksMessage(:final tasks):
                if (sessionId != null) {
                  _patchSessionBackgroundTaskCount(sessionId, tasks);
                }
                _taggedMessageController.add((msg, sessionId));
                _messageController.add(msg);
              case ConversationQueueMessage(:final items):
                if (sessionId != null) {
                  _patchSessionQueuedInput(
                    sessionId,
                    items.isNotEmpty ? items.first : null,
                  );
                }
                _taggedMessageController.add((msg, sessionId));
                _messageController.add(msg);
              case AssistantServerMessage(:final message):
                if (sessionId != null) {
                  _patchSessionLastMessage(sessionId, message);
                }
                _taggedMessageController.add((msg, sessionId));
                _messageController.add(msg);
              case PermissionRequestMessage():
                if (sessionId != null) {
                  _patchSessionPendingInput(sessionId, msg);
                }
                _taggedMessageController.add((msg, sessionId));
                _messageController.add(msg);
              case ToolResultMessage(
                :final toolUseId,
                :final permissionOutcome,
              ):
                if (sessionId != null) {
                  final idx = _sessions.indexWhere((s) => s.id == sessionId);
                  final pendingInput = idx < 0
                      ? null
                      : _sessions[idx].pendingPermission;
                  final sessionSnapshotFollowsOutcome =
                      permissionOutcome != null;
                  if (!sessionSnapshotFollowsOutcome &&
                      toolResultResolvesPendingInput(
                        pendingInput: pendingInput,
                        toolUseId: toolUseId,
                      )) {
                    clearSessionPendingInput(sessionId);
                  }
                }
                _taggedMessageController.add((msg, sessionId));
                _messageController.add(msg);
              case PermissionResolvedMessage(:final toolUseId):
                if (sessionId != null) {
                  final idx = _sessions.indexWhere((s) => s.id == sessionId);
                  final pendingInput = idx < 0
                      ? null
                      : _sessions[idx].pendingPermission;
                  if (pendingInput?.toolUseId == toolUseId) {
                    clearSessionPendingInput(sessionId);
                  }
                }
                _taggedMessageController.add((msg, sessionId));
                _messageController.add(msg);
              case SystemMessage(:final permissionMode):
                if (msg.subtype == 'session_created') {
                  _clearPendingSessionActionFor(msg);
                } else if (msg.subtype == 'session_resume_started') {
                  _markPendingSessionActionProcessing(msg);
                } else if (msg.subtype == 'session_resume_failed') {
                  _clearFailedResumeAction(msg);
                }
                if (sessionId != null && permissionMode != null) {
                  _patchSessionPermissionMode(
                    sessionId,
                    permissionMode,
                    provider: msg.provider,
                    executionMode: msg.executionMode,
                    planMode: msg.planMode,
                    approvalPolicy: msg.approvalPolicy,
                    approvalsReviewer: msg.approvalsReviewer,
                    codexPermissionsMode: msg.codexPermissionsMode,
                  );
                }
                if (sessionId != null) {
                  _patchSessionSystemSettings(sessionId, msg);
                }
                _taggedMessageController.add((msg, sessionId));
                _messageController.add(msg);
              case StatusMessage(:final status):
                // Patch cached session list so the session list screen
                // reflects status changes in real-time.
                if (sessionId != null) {
                  _patchSessionStatus(sessionId, status);
                }
                _taggedMessageController.add((msg, sessionId));
                _messageController.add(msg);
              case ResultMessage(:final subtype) when subtype == 'stopped':
                if (sessionId != null) {
                  clearExplorerHistory(sessionId);
                  _sessions = _sessions
                      .where((session) => session.id != sessionId)
                      .toList();
                  _publishSessionList();
                  _sessionStoppedController.add(sessionId);
                  clearDiffImageCache();
                }
                _taggedMessageController.add((msg, sessionId));
                _messageController.add(msg);
              case ErrorMessage(:final message):
                _routeProjectRequestError(msg);
                _rememberRequestError(msg);
                _clearPendingStartRejectedBy(msg);
                final isDownloadResponse = _isFileDownloadResponseError(msg);
                final isUploadResponse = _isFileUploadResponseError(msg);
                if (isDownloadResponse || isUploadResponse) {
                  if (isDownloadResponse) {
                    _legacyFileDownloadResponseDeadline = null;
                  }
                  if (isUploadResponse) {
                    _legacyFileUploadResponseDeadline = null;
                  }
                  _messageController.add(msg);
                } else {
                  if (msg.errorCode == 'unsupported_message' &&
                      message == 'get_history_delta') {
                    _fallbackPendingHistoryDeltaRequests();
                  }
                  if (msg.errorCode == 'unsupported_message' &&
                      message == 'resolve_session_link') {
                    _completePendingSessionLinkResolutionsAsUnsupported();
                  } else if (msg.errorCode == 'unsupported_message' &&
                      (_pinMessageTypes.contains(message) ||
                          _sharedStateMessageTypes.contains(message))) {
                    // A Bridge without shared pins: the pins stay on this
                    // device (docs/pin-sync.md).
                  } else {
                    logger.error('Bridge error: $message');
                    if (sessionId != null) {
                      _taggedMessageController.add((msg, sessionId));
                    }
                    _messageController.add(msg);
                  }
                }
              case SessionLinkResolutionMessage(:final requestId):
                final completer = _pendingSessionLinkResolutions.remove(
                  requestId,
                );
                if (completer != null && !completer.isCompleted) {
                  completer.complete(SessionLinkResolveResult.resolved(msg));
                }
              case PushRegistrationResultMessage():
                // Global settings state consumes this acknowledgement. Do not
                // route its token through per-session chat streams.
                _messageController.add(msg);
              case FileRevealResultMessage():
                _messageController.add(msg);
              case GitLogResultMessage() || GitCommitDiffResultMessage():
                // The history screens correlate these by requestId.
                _messageController.add(msg);
              case FileEditContentMessage() ||
                  WriteFileResultMessage() ||
                  AiSettingsListMessage():
                // The editor correlates these by requestId.
                _messageController.add(msg);
              case GitHubListResultMessage() || GitHubItemResultMessage():
                // The GitHub screen correlates these by requestId. They are
                // project-scoped and never belong to a chat transcript.
                _messageController.add(msg);
              case FileDownloadReadyMessage():
                // File transfer dialogs consume this correlated global
                // response. It must never become a chat transcript entry.
                _legacyFileDownloadResponseDeadline = null;
                _messageController.add(msg);
              case FileUploadReadyMessage() || FileUploadCompleteMessage():
                // Upload dialogs consume correlated global responses. Keep
                // transfer protocol messages out of chat transcripts.
                _legacyFileUploadResponseDeadline = null;
                _messageController.add(msg);
              default:
                _taggedMessageController.add((msg, sessionId));
                _messageController.add(msg);
            }
          } catch (e, st) {
            logger.error('WS parse error', e, st);
            final errorMsg = ErrorMessage(message: 'Parse error: $e');
            _taggedMessageController.add((errorMsg, null));
            _messageController.add(errorMsg);
          }
        },
        onError: (error, stackTrace) {
          if (epoch != _connectionEpoch) return;
          logger.error('WS stream error', error, stackTrace);
          _protocolCapabilities = const {};
          _setBridgeConnectionState(BridgeConnectionState.disconnected);
          _clearTransportScopedRequestState();
          _requeueInFlightInputMessages();
          _requeueInFlightPendingMessages();
          _scheduleReconnect();
        },
        onDone: () {
          if (epoch != _connectionEpoch) return;
          _channel = null;
          _protocolCapabilities = const {};
          _clearTransportScopedRequestState();
          if (!_intentionalDisconnect &&
              channel.closeCode == bridgeUnauthorizedCloseCode) {
            // Retrying with the same key cannot succeed. Stop the reconnect
            // loop and let the UI ask the user to re-pair.
            logger.info('Bridge rejected the API key (close code 4001)');
            _reconnectTimer?.cancel();
            _reconnectTimer = null;
            _setAuthRejection(BridgeAuthRejection.fromUrl(url));
            _setBridgeConnectionState(BridgeConnectionState.disconnected);
            _requeueInFlightInputMessages();
            _requeueInFlightPendingMessages();
          } else if (!_intentionalDisconnect) {
            _setBridgeConnectionState(BridgeConnectionState.disconnected);
            _requeueInFlightInputMessages();
            _requeueInFlightPendingMessages();
            _scheduleReconnect();
          } else {
            _setBridgeConnectionState(BridgeConnectionState.disconnected);
          }
        },
      );
      unawaited(
        channel.ready
            .then((_) {
              if (epoch != _connectionEpoch ||
                  !identical(_channel, channel) ||
                  _intentionalDisconnect) {
                return;
              }
              _setBridgeConnectionState(BridgeConnectionState.connected);
              _reconnectAttempt = 0;
              if (_deliveryHandshakeEpoch != epoch) {
                send(_deliveryCapabilities());
                _deliveryHandshakeEpoch = epoch;
              }
              if (_protocolCompatibility?.isCompatible ?? false) {
                _flushMessageQueue();
              }
            })
            .catchError((Object error, StackTrace stackTrace) {
              if (epoch != _connectionEpoch || _intentionalDisconnect) return;
              logger.error('WS handshake failed', error, stackTrace);
              _setBridgeConnectionState(BridgeConnectionState.disconnected);
              _requeueInFlightInputMessages();
              _requeueInFlightPendingMessages();
              _scheduleReconnect();
            }),
      );
    } catch (e, st) {
      logger.error('WS connect failed', e, st);
      _setBridgeConnectionState(BridgeConnectionState.disconnected);
      _scheduleReconnect();
    }
  }

  bool _isFileDownloadResponseError(ErrorMessage message) {
    if (message.errorCode?.startsWith('file_download_') ?? false) return true;
    if (message.errorCode == 'unsupported_message' &&
        message.message == 'prepare_file_download') {
      return true;
    }
    final deadline = _legacyFileDownloadResponseDeadline;
    return message.errorCode == null &&
        message.message == 'Invalid message format' &&
        deadline != null &&
        DateTime.now().isBefore(deadline);
  }

  /// Errors that answer a request by id, kept briefly so a page that starts
  /// listening after the request was sent (a pending session route) can still
  /// see an immediate rejection.
  final Map<String, ErrorMessage> _recentRequestErrors = {};

  void _rememberRequestError(ErrorMessage message) {
    final requestId = message.requestId;
    if (requestId == null || requestId.isEmpty) return;
    _recentRequestErrors.remove(requestId);
    _recentRequestErrors[requestId] = message;
    while (_recentRequestErrors.length > 20) {
      _recentRequestErrors.remove(_recentRequestErrors.keys.first);
    }
  }

  /// Settings a new Antigravity session was asked to start with, by the
  /// request id of its `start`. The chat shows them while the agent starts.
  final _antigravityStartSettings = <String, AntigravitySettings>{};

  void rememberAntigravityStartSettings(
    String requestId,
    AntigravitySettings settings,
  ) {
    _antigravityStartSettings
      ..clear()
      ..[requestId] = settings;
  }

  AntigravitySettings? takeAntigravityStartSettings(String requestId) =>
      _antigravityStartSettings.remove(requestId);

  /// Returns and forgets an error that already answered [requestId].
  ErrorMessage? takeRequestError(String requestId) =>
      _recentRequestErrors.remove(requestId);

  void _routeProjectRequestError(ErrorMessage message) {
    if (_acceptLegacyWorktreeRemoveError(message)) return;
    final requestId = message.requestId;
    if (requestId == null) return;
    final projectPath = message.path;
    bool family(String name) => requestId.startsWith('$name-');

    if (family('file-list')) {
      final accepted = _acceptFileListResponse(
        FileListMessage(
          projectPath: projectPath,
          requestId: requestId,
          files: const [],
          error: message.message,
        ),
      );
      if (accepted != null) {
        _fileListMessageController.add(accepted);
        final path = accepted.projectPath;
        if (path != null) {
          final state = _fileListScopeState(path);
          state.message = accepted;
          state.controller.add(accepted);
        }
      }
      return;
    }
    if (family('worktree-list')) {
      final accepted = _acceptWorktreeListResponse(
        WorktreeListMessage(
          projectPath: projectPath,
          requestId: requestId,
          worktrees: const [],
          error: message.message,
        ),
      );
      if (accepted != null) _worktreeListController.add(accepted);
      return;
    }
    if (family('worktree-remove')) {
      final pending = _pendingWorktreeRemoveRequestsById.remove(requestId);
      _worktreeRemoveTimeoutTimers.remove(requestId)?.cancel();
      if (pending != null) {
        _messageController.add(
          WorktreeRemovedMessage(
            projectPath: pending.projectPath,
            requestId: requestId,
            worktreePath: pending.worktreePath,
            error: message.message,
          ),
        );
      }
      _dispatchNextLegacyWorktreeRemoveRequest();
      return;
    }
    if (family('git-diff')) {
      _diffResultController.add(
        DiffResultMessage(
          projectPath: projectPath,
          requestId: requestId,
          diff: '',
          error: message.message,
          errorCode: message.errorCode,
        ),
      );
      return;
    }

    if (family('git-stage')) {
      _gitStageResultController.add(
        GitStageResultMessage(
          projectPath: projectPath,
          requestId: requestId,
          success: false,
          error: message.message,
        ),
      );
    } else if (family('git-unstage-hunks')) {
      _gitUnstageHunksResultController.add(
        GitUnstageHunksResultMessage(
          projectPath: projectPath,
          requestId: requestId,
          success: false,
          error: message.message,
        ),
      );
    } else if (family('git-unstage')) {
      _gitUnstageResultController.add(
        GitUnstageResultMessage(
          projectPath: projectPath,
          requestId: requestId,
          success: false,
          error: message.message,
        ),
      );
    } else if (family('git-commit')) {
      _gitCommitResultController.add(
        GitCommitResultMessage(
          projectPath: projectPath,
          requestId: requestId,
          success: false,
          error: message.message,
        ),
      );
    } else if (family('git-push')) {
      _gitPushResultController.add(
        GitPushResultMessage(
          projectPath: projectPath,
          requestId: requestId,
          success: false,
          error: message.message,
        ),
      );
    } else if (family('git-create-branch')) {
      _gitCreateBranchResultController.add(
        GitCreateBranchResultMessage(
          projectPath: projectPath,
          requestId: requestId,
          success: false,
          error: message.message,
        ),
      );
    } else if (family('git-checkout-branch')) {
      _gitCheckoutBranchResultController.add(
        GitCheckoutBranchResultMessage(
          projectPath: projectPath,
          requestId: requestId,
          success: false,
          error: message.message,
        ),
      );
    } else if (family('git-branches')) {
      _gitBranchesResultController.add(
        GitBranchesResultMessage(
          projectPath: projectPath,
          requestId: requestId,
          current: '',
          branches: const [],
          error: message.message,
        ),
      );
    } else if (family('git-revert-file')) {
      _gitRevertFileResultController.add(
        GitRevertFileResultMessage(
          projectPath: projectPath,
          requestId: requestId,
          success: false,
          error: message.message,
        ),
      );
    } else if (family('git-revert-hunks')) {
      _gitRevertHunksResultController.add(
        GitRevertHunksResultMessage(
          projectPath: projectPath,
          requestId: requestId,
          success: false,
          error: message.message,
        ),
      );
    } else if (family('git-fetch')) {
      _gitFetchResultController.add(
        GitFetchResultMessage(
          projectPath: projectPath,
          requestId: requestId,
          success: false,
          error: message.message,
        ),
      );
    } else if (family('git-pull')) {
      _gitPullResultController.add(
        GitPullResultMessage(
          projectPath: projectPath,
          requestId: requestId,
          success: false,
          error: message.message,
        ),
      );
    } else if (family('git-remote-status')) {
      _gitRemoteStatusResultController.add(
        GitRemoteStatusResultMessage(
          projectPath: projectPath,
          requestId: requestId,
          ahead: 0,
          behind: 0,
          branch: '',
          hasUpstream: false,
          error: message.message,
        ),
      );
    } else if (family('git-status') && projectPath != null) {
      _gitStatusResultController.add(
        GitStatusResultMessage(
          projectPath: projectPath,
          requestId: requestId,
          sessionId: message.sessionId,
          hasUncommittedChanges: false,
          stagedCount: 0,
          unstagedCount: 0,
          untrackedCount: 0,
          error: message.message,
        ),
      );
    }
  }

  bool _acceptLegacyWorktreeRemoveError(ErrorMessage message) {
    if (supportsProjectRequestCorrelation ||
        message.requestId != null ||
        _pendingWorktreeRemoveRequestsById.length != 1) {
      return false;
    }

    final explicitlyTargetsRemoval = message.message.startsWith(
      'Failed to remove worktree:',
    );
    if (!explicitlyTargetsRemoval) return false;

    final entry = _pendingWorktreeRemoveRequestsById.entries.single;
    _pendingWorktreeRemoveRequestsById.remove(entry.key);
    _worktreeRemoveTimeoutTimers.remove(entry.key)?.cancel();
    _messageController.add(
      WorktreeRemovedMessage(
        projectPath: entry.value.projectPath,
        requestId: entry.key,
        worktreePath: entry.value.worktreePath,
        error: message.message,
      ),
    );
    _dispatchNextLegacyWorktreeRemoveRequest();
    return true;
  }

  static const _sharedStateMessageTypes = {
    'get_shared_state',
    'set_shared_state',
    'seed_shared_state',
  };

  static const _pinMessageTypes = {
    'get_pins',
    'set_session_pin',
    'set_project_pin',
  };

  bool _isFileUploadResponseError(ErrorMessage message) {
    if (message.errorCode?.startsWith('file_upload_') ?? false) return true;
    if (message.errorCode == 'unsupported_message' &&
        (message.message == 'prepare_file_upload' ||
            message.message == 'finalize_file_upload')) {
      return true;
    }
    final deadline = _legacyFileUploadResponseDeadline;
    return message.errorCode == null &&
        message.message == 'Invalid message format' &&
        deadline != null &&
        DateTime.now().isBefore(deadline);
  }

  bool sameBridgeTarget(String left, String right) {
    final leftUri = Uri.tryParse(left);
    final rightUri = Uri.tryParse(right);
    if (leftUri == null || rightUri == null) return left == right;
    return bridgeTargetKey(leftUri) == bridgeTargetKey(rightUri);
  }

  void _clearBridgeScopedState({
    required bool clearOfflineQueue,
    bool preserveQueuedInputs = false,
  }) {
    _completePendingSessionLinkResolutions(
      const SessionLinkResolveResult.unavailable(),
    );
    _sessions = const [];
    _recentSessions = const [];
    _pinnedRecentExtras = const [];
    _lastRecentSessionsMessage = null;
    _recentSessionsHasMore = false;
    _appendMode = false;
    _clearRecentSessionsRequestState();
    _clearPendingGalleryRequests();
    _currentProjectFilter = null;
    _currentExtraFilters = RecentSessionsExtraFilters.none;
    _galleryImages = const [];
    for (final state in _galleryScopeStates.values) {
      state.images = const [];
      state.controller.add(const []);
    }
    _projectHistory = const [];
    _projectsState = const ProjectsMessage(projects: []);
    if (!_projectsController.isClosed) {
      _projectsController.add(_projectsState);
    }
    _allowedDirs = const [];
    _claudeModels = const [];
    _claudeModelOptions = const [];
    _claudeModelEfforts = const {};
    _codexModels = const [];
    _codexModelReasoningEfforts = const {};
    _codexModelServiceTiers = const {};
    _codexModelServiceTierMetadata = const {};
    _codexProfiles = const [];
    _defaultCodexProfile = null;
    _codexAutoReviewDisabled = false;
    _bridgeVersion = null;
    _protocolCompatibility = null;
    _protocolCapabilities = const {};
    _promptHistoryBridgeId = null;
    _lastUsageResult = null;
    _antigravityCatalog = null;
    _antigravityCatalogRequested = false;
    _pendingHistoryDeltaSinceSeq.clear();
    _inFlightNonReplayableToolActions.clear();
    _respondedToolUseIds.clear();
    _deliveryPendingInputs.clear();
    for (final timer in _deliveryPendingVisibilityTimers.values) {
      timer.cancel();
    }
    _deliveryPendingVisibilityTimers.clear();
    _runtimeStore.clearAll();
    clearDiffImageCache();

    _publishSessionList();
    _publishRecentSessions();
    _galleryController.add(_galleryImages);
    _projectHistoryController.add(_projectHistory);
    _fileListController.add(const []);
    _fileListMessageController.add(const FileListMessage(files: []));
    _pendingFileListProjectsByRequestId.clear();
    _latestFileListRequestIdsByProject.clear();
    _queuedLegacyFileListProjects.clear();
    _pendingWorktreeListProjectsByRequestId.clear();
    _latestWorktreeListRequestIdsByProject.clear();
    _queuedLegacyWorktreeListProjects.clear();
    _pendingWorktreeRemoveRequestsById.clear();
    _queuedLegacyWorktreeRemoveRequests.clear();
    _legacyWorktreeRemoveFamilyQuarantined = false;
    for (final timer in _worktreeRemoveTimeoutTimers.values) {
      timer.cancel();
    }
    _worktreeRemoveTimeoutTimers.clear();
    for (final state in _fileListScopeStates.values) {
      state.message = const FileListMessage(files: []);
      state.controller.add(state.message);
    }

    if (clearOfflineQueue) {
      _clearOfflinePendingState(preserveInputs: preserveQueuedInputs);
    }
  }

  void _clearOfflinePendingState({bool preserveInputs = false}) {
    final retainedInputs = <String, ClientMessage>{};
    if (preserveInputs) {
      for (final message in [..._messageQueue, ..._flushingMessageQueue]) {
        if (message.type != 'input') continue;
        final key = offlineMessageDedupeKey(message) ?? message.toJson();
        if (_inFlightInputMessages.containsKey(key)) continue;
        retainedInputs[key] = message;
      }
    }

    _offlineQueueGeneration++;
    _messageQueue.clear();
    _flushingMessageQueue.clear();
    _inFlightPendingMessages.clear();
    if (!preserveInputs) {
      _inFlightInputMessages.clear();
    }
    for (final timer in _inFlightPendingVisibilityTimers.values) {
      timer.cancel();
    }
    _inFlightPendingVisibilityTimers.clear();
    _visibleInFlightPendingKeys.clear();
    for (final message in retainedInputs.values) {
      _addQueuedMessageIfAbsent(message);
    }
    _offlinePendingActions = const [];
    _offlinePendingActionsController.add(_offlinePendingActions);
    _offlineQueueRestore = Future.value();
    unawaited(_persistOfflinePendingMessages());
  }

  void _rejectIncompatibleBridgeProtocol(
    ProtocolCompatibility compatibility, {
    String? bridgeMessage,
  }) {
    final rejectedChannel = _channel;
    final rejectedSubscription = _channelSub;
    _intentionalDisconnect = true;
    _connectionEpoch++;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _channel = null;
    _channelSub = null;
    if (rejectedSubscription != null) {
      unawaited(rejectedSubscription.cancel());
    }
    _requeueInFlightInputMessages();
    _requeueInFlightPendingMessages();
    _clearBridgeScopedState(clearOfflineQueue: false);
    _protocolCompatibility = compatibility;
    final message =
        bridgeMessage ??
        (compatibility.malformedBridgeRange
            ? 'Bridge advertised a malformed protocol range.'
            : 'App protocol range '
                  '$appProtocolMinVersion-$appProtocolMaxVersion '
                  'does not overlap Bridge protocol range '
                  '${compatibility.bridgeMinVersion}-'
                  '${compatibility.bridgeMaxVersion}.');
    final error = ErrorMessage(
      message: message,
      errorCode: 'incompatible_protocol',
      protocolVersion: compatibility.bridgeMaxVersion > 0
          ? compatibility.bridgeMaxVersion
          : null,
      minimumProtocolVersion: compatibility.bridgeMinVersion > 0
          ? compatibility.bridgeMinVersion
          : null,
    );
    _taggedMessageController.add((error, null));
    _messageController.add(error);
    _setBridgeConnectionState(BridgeConnectionState.disconnected);
    rejectedChannel?.sink.close(4406, 'Incompatible protocol version');
  }

  void _handleHistoryDelta(String sessionId, HistoryDeltaMessage msg) {
    _clearInputsAcceptedByHistory(sessionId, msg.entries);
    final previousSnapshot = _runtimeStore.snapshot(sessionId);
    final hadCachedTimeline = previousSnapshot.messages.isNotEmpty;
    final previousLatestSeq = previousSnapshot.historySeq;
    final previousCachedSeq = previousSnapshot.cachedHistorySeq;
    final shouldReplace =
        hadCachedTimeline &&
        ((previousCachedSeq == 0 && msg.fromSeq <= 1) ||
            (msg.fromSeq <= previousCachedSeq + 1 &&
                msg.fromSeq <= previousLatestSeq));
    _pendingHistoryDeltaSinceSeq.remove(sessionId);
    _runtimeStore.applyServerMessage(sessionId, msg);

    if (shouldReplace) {
      final history = HistoryMessage(
        messages: _runtimeStore.messages(sessionId),
        olderHistoryAvailable: cachedSessionOlderHistoryAvailable(sessionId),
      );
      _taggedMessageController.add((history, sessionId));
      _messageController.add(history);
    } else {
      final messages = msg.entries.map((entry) => entry.message).toList();
      for (final message in messages) {
        _taggedMessageController.add((message, sessionId));
        _messageController.add(message);
      }
    }

    final status = msg.status;
    if (status != null) {
      _patchSessionStatus(sessionId, status);
      final statusMessage = StatusMessage(status: status);
      _runtimeStore.applyServerMessage(sessionId, statusMessage);
      _taggedMessageController.add((statusMessage, sessionId));
      _messageController.add(statusMessage);
    }
  }

  void _handleHistorySnapshot(String sessionId, HistorySnapshotMessage msg) {
    _clearInputsAcceptedByHistory(sessionId, msg.entries);
    _pendingHistoryDeltaSinceSeq.remove(sessionId);
    _runtimeStore.applyServerMessage(sessionId, msg);

    final history = HistoryMessage(
      messages: msg.entries.map((entry) => entry.message).toList(),
      olderHistoryAvailable: cachedSessionOlderHistoryAvailable(sessionId),
    );
    _taggedMessageController.add((history, sessionId));
    _messageController.add(history);

    final status = msg.status;
    if (status != null) {
      _patchSessionStatus(sessionId, status);
      final statusMessage = StatusMessage(status: status);
      _runtimeStore.applyServerMessage(sessionId, statusMessage);
      _taggedMessageController.add((statusMessage, sessionId));
      _messageController.add(statusMessage);
    }
  }

  void _clearInputsAcceptedByHistory(
    String sessionId,
    Iterable<HistoryEntry> entries,
  ) {
    for (final entry in entries) {
      final message = entry.message;
      if (message case UserInputMessage(:final clientMessageId)
          when clientMessageId != null) {
        _clearInFlightInputMessage('input:$sessionId:$clientMessageId');
      }
    }
  }

  void _fallbackPendingHistoryDeltaRequests() {
    if (_pendingHistoryDeltaSinceSeq.isEmpty) return;
    final sessionIds = List<String>.from(_pendingHistoryDeltaSinceSeq.keys);
    _pendingHistoryDeltaSinceSeq.clear();
    for (final sessionId in sessionIds) {
      send(ClientMessage.getHistory(sessionId));
    }
  }

  void _scheduleReconnect() {
    if (_intentionalDisconnect || _lastUrl == null) return;
    if (_authRejection != null) return;
    if (_reconnectTimer?.isActive ?? false) {
      _setBridgeConnectionState(BridgeConnectionState.reconnecting);
      return;
    }

    _reconnectAttempt++;
    final delay = min(pow(2, _reconnectAttempt).toInt(), _maxReconnectDelay);
    _setBridgeConnectionState(BridgeConnectionState.reconnecting);
    _reconnectTimer = Timer(Duration(seconds: delay), () {
      if (_lastUrl != null && !_intentionalDisconnect) {
        connect(_lastUrl!);
      }
    });
  }

  @override
  Future<void> queueInput(ClientMessage message) async {
    if (_disposed) throw StateError('BridgeService is disposed');
    if (message.type != 'input') {
      throw ArgumentError.value(message.type, 'message.type', 'Expected input');
    }

    await _ensureOfflineQueueRestored();
    final queuedMessage = _scopeInputToBridge(message);
    final dedupeKey = offlineMessageDedupeKey(queuedMessage);
    bool isDuplicate(ClientMessage queued) {
      if (dedupeKey != null) {
        return offlineMessageDedupeKey(queued) == dedupeKey;
      }
      return queued.toJson() == message.toJson();
    }

    final alreadyPending = [
      ..._messageQueue,
      ..._flushingMessageQueue,
      ..._inFlightInputMessages.values,
    ].any(isDuplicate);
    final didAdd = !alreadyPending && _addQueuedMessageIfAbsent(queuedMessage);
    if (didAdd) _publishOfflinePendingActions();

    try {
      await _persistOfflinePendingMessages(requireSuccess: true);
    } catch (_) {
      if (didAdd) {
        _messageQueue.removeWhere((queued) => identical(queued, queuedMessage));
        _publishOfflinePendingActions();
        unawaited(_persistOfflinePendingMessages());
      }
      rethrow;
    }

    _flushMessageQueue();
  }

  ClientMessage _scopeInputToBridge(ClientMessage message) {
    if (message.type != 'input') return message;
    final origin = message.originBridgeInstanceId;
    if (origin != null && origin != 'legacy-endpoint:$_currentBridgeTarget') {
      return message;
    }
    return message.withOriginBridgeInstanceId(_inputBridgeIdentity);
  }

  @override
  bool inputDeliveryWasAttempted({
    required String sessionId,
    required String clientMessageId,
  }) => _inFlightInputMessages.containsKey('input:$sessionId:$clientMessageId');

  @override
  void send(ClientMessage message) {
    if (_disposed) return;
    if (!_canSendCodexServiceTier(message)) return;
    message = _scopeInputToBridge(message);
    if (message.type == 'input' &&
        (_inputBridgeIdentity == null ||
            message.originBridgeInstanceId != _inputBridgeIdentity)) {
      _queueOfflineMessage(message);
      return;
    }
    if (message.type == 'prepare_file_download') {
      _legacyFileDownloadResponseDeadline = DateTime.now().add(
        const Duration(seconds: 20),
      );
    }
    if (message.type == 'prepare_file_upload' ||
        message.type == 'finalize_file_upload') {
      _legacyFileUploadResponseDeadline = DateTime.now().add(
        const Duration(seconds: 20),
      );
    }
    onOutgoingMessage?.call(message);
    if (_disposed) return;
    final canSendBeforeNegotiation = message.type == 'client_capabilities';
    final protocolReady = _protocolCompatibility?.isCompatible ?? false;
    if (_channel != null &&
        isConnected &&
        (canSendBeforeNegotiation || protocolReady)) {
      if (!_trackInFlightPendingMessage(message)) return;
      _trackInFlightInputMessage(message);
      _trackNonReplayableToolAction(message);
      try {
        _channel!.sink.add(_messageForCurrentProtocol(message).toJson());
      } catch (error, stackTrace) {
        _clearNonReplayableToolAction(message);
        logger.warning('WS send failed; reconnecting', error, stackTrace);
        if (message.type == 'input') {
          final dedupeKey = offlineMessageDedupeKey(message);
          if (dedupeKey != null) _inFlightInputMessages.remove(dedupeKey);
          final didRequeue = _addQueuedMessageIfAbsent(message);
          if (didRequeue) _publishOfflinePendingActions();
          unawaited(_persistOfflinePendingMessages());
        } else {
          _queueOfflineMessage(message);
        }
        _setBridgeConnectionState(BridgeConnectionState.disconnected);
        _scheduleReconnect();
        return;
      }
      _markScopedRequestSent(message);
    } else {
      _queueOfflineMessage(message);
    }
  }

  /// Check again at send time, including queued resumes after reconnecting.
  bool _canSendCodexServiceTier(ClientMessage message) {
    if (message.type != 'start' &&
        message.type != 'resume_session' &&
        message.type != 'set_codex_speed') {
      return true;
    }
    final payload = jsonDecode(message.toJson()) as Map<String, dynamic>;
    final rawTier = payload['serviceTier'] as String?;
    if (rawTier == null) return true;
    final speed = codexSpeedFromRaw(rawTier);
    if (speed == CodexSpeed.standard || speed == CodexSpeed.fast) return true;
    // Wait for negotiation before checking the catalog of a queued request.
    if (!isConnected || !(_protocolCompatibility?.isCompatible ?? false)) {
      return true;
    }
    final sessionId = payload['sessionId'] as String?;
    final session = _sessions.where((item) => item.id == sessionId).firstOrNull;
    final model =
        payload['model'] as String? ??
        (message.type == 'set_codex_speed' ? session?.codexModel : null);
    // A start/resume profile can select a model different from the old session.
    // The Bridge resolves and validates it; active speed changes need a model.
    if (supportsCodexServiceTiers &&
        model == null &&
        message.type != 'set_codex_speed') {
      return true;
    }
    final available = _codexModelServiceTierMetadata[model] ?? const [];
    if (supportsCodexServiceTiers && available.contains(speed)) return true;
    if (message.type == 'resume_session') {
      final failed = SystemMessage(
        subtype: 'session_resume_failed',
        sourceSessionId: sessionId,
        provider: payload['provider'] as String?,
        projectPath: payload['projectPath'] as String?,
        resumeRequestId: payload['resumeRequestId'] as String?,
      );
      _taggedMessageController.add((failed, sessionId));
      _messageController.add(failed);
    }
    final error = ErrorMessage(
      message: 'The selected Codex speed is unavailable on this Bridge or model. Choose a supported speed.',
      errorCode: 'codex_service_tier_unavailable',
      sessionId: sessionId,
      requestId:
          payload['requestId'] as String? ??
          payload['resumeRequestId'] as String?,
    );
    _taggedMessageController.add((error, sessionId));
    _messageController.add(error);
    return false;
  }

  void _queueOfflineMessage(ClientMessage message) {
    // Finder actions are immediate local UI commands, never replay after reconnect.
    if (message.type == 'reveal_file' || message.type == 'reveal_file_local') {
      return;
    }
    // The GitHub screen fails its pending request on disconnect and requests
    // again itself, so a replayed read would only answer a forgotten id.
    if (message.type == 'github_list' || message.type == 'github_item') {
      return;
    }
    // The history screens do the same for their reads.
    if (message.type == 'git_log' || message.type == 'git_commit_diff') {
      return;
    }
    // The editor fails its pending request on disconnect. A save must never
    // replay later: the file may have changed, and the text would otherwise
    // sit in the persisted queue.
    if (message.type == 'read_file_for_edit' ||
        message.type == 'write_file' ||
        message.type == 'list_ai_settings') {
      return;
    }
    // SharedStateSync keeps its own pending writes and sends them again
    // after each reconnect.
    if (_sharedStateMessageTypes.contains(message.type)) return;
    // One pending pin request is enough; the latest carries the latest seed.
    if (message.type == 'get_pins') {
      _messageQueue.removeWhere((queued) => queued.type == 'get_pins');
    }
    final dedupeKey = offlineMessageDedupeKey(message);
    if (dedupeKey != null) {
      _clearInFlightPendingMessage(dedupeKey);
      _clearInFlightInputMessage(dedupeKey);
    }
    final didAdd = _addQueuedMessageIfAbsent(message);
    if (didAdd || isPersistableOfflineMessage(message)) {
      _publishOfflinePendingActions();
    }
    if (isPersistableOfflineMessage(message)) {
      unawaited(_persistOfflinePendingMessages());
    }
  }

  /// Types of the messages waiting to be sent after a reconnect.
  @visibleForTesting
  List<String> get debugQueuedMessageTypes => [
    for (final message in _messageQueue) message.type,
  ];

  bool _addQueuedMessageIfAbsent(ClientMessage message) {
    final dedupeKey = offlineMessageDedupeKey(message);
    final shouldSkip =
        dedupeKey != null &&
        _messageQueue.any((queued) {
          return offlineMessageDedupeKey(queued) == dedupeKey;
        });
    if (shouldSkip) return false;
    _messageQueue.add(message);
    return true;
  }

  bool _trackInFlightPendingMessage(ClientMessage message) {
    final dedupeKey = offlineMessageDedupeKey(message);
    if (dedupeKey == null || _offlinePendingActionFor(message) == null) {
      return true;
    }
    final isQueued = _messageQueue.any((queued) {
      return offlineMessageDedupeKey(queued) == dedupeKey;
    });
    if (isQueued || _inFlightPendingMessages.containsKey(dedupeKey)) {
      _publishOfflinePendingActions();
      return false;
    }
    _inFlightPendingMessages[dedupeKey] = message;
    _scheduleInFlightPendingVisibility(dedupeKey);
    if (isPersistableOfflineMessage(message)) {
      unawaited(_persistOfflinePendingMessages());
    }
    return true;
  }

  void _scheduleInFlightPendingVisibility(String dedupeKey) {
    _inFlightPendingVisibilityTimers[dedupeKey]?.cancel();
    _inFlightPendingVisibilityTimers[dedupeKey] = Timer(
      _inFlightPendingVisibilityDelay,
      () {
        _inFlightPendingVisibilityTimers.remove(dedupeKey);
        if (!_inFlightPendingMessages.containsKey(dedupeKey)) return;
        _visibleInFlightPendingKeys.add(dedupeKey);
        _publishOfflinePendingActions();
      },
    );
  }

  void _clearInFlightPendingMessage(String dedupeKey) {
    final removed = _inFlightPendingMessages.remove(dedupeKey);
    _visibleInFlightPendingKeys.remove(dedupeKey);
    _inFlightPendingVisibilityTimers.remove(dedupeKey)?.cancel();
    if (removed != null && isPersistableOfflineMessage(removed)) {
      unawaited(_persistOfflinePendingMessages());
    }
  }

  void _trackInFlightInputMessage(ClientMessage message) {
    if (message.type != 'input') return;
    final dedupeKey = offlineMessageDedupeKey(message);
    if (dedupeKey == null) return;
    _inFlightInputMessages[dedupeKey] = message;
    if (isPersistableOfflineMessage(message)) {
      unawaited(_persistOfflinePendingMessages());
    }
  }

  void _trackNonReplayableToolAction(ClientMessage message) {
    if (message.type != 'approve' &&
        message.type != 'approve_always' &&
        message.type != 'reject' &&
        message.type != 'answer' &&
        message.type != 'install_tool_suggestion') {
      return;
    }
    final json = jsonDecode(message.toJson()) as Map<String, dynamic>;
    final toolUseId = (json['toolUseId'] ?? json['id']) as String?;
    if (toolUseId != null && toolUseId.isNotEmpty) {
      _inFlightNonReplayableToolActions.add((
        sessionId: json['sessionId'] as String?,
        toolUseId: toolUseId,
      ));
    }
  }

  void _clearNonReplayableToolAction(ClientMessage message) {
    final json = jsonDecode(message.toJson()) as Map<String, dynamic>;
    final toolUseId = (json['toolUseId'] ?? json['id']) as String?;
    if (toolUseId != null) {
      _inFlightNonReplayableToolActions.remove((
        sessionId: json['sessionId'] as String?,
        toolUseId: toolUseId,
      ));
    }
  }

  void _clearDeliveredNonReplayableToolAction(
    ServerMessage message, {
    required String? sessionId,
  }) {
    final toolUseId = switch (message) {
      PermissionResolvedMessage(:final toolUseId) => toolUseId,
      ToolResultMessage(:final toolUseId) => toolUseId,
      ErrorMessage(:final toolUseId) => toolUseId,
      _ => null,
    };
    if (toolUseId != null) {
      _inFlightNonReplayableToolActions.remove((
        sessionId: sessionId,
        toolUseId: toolUseId,
      ));
    }

    switch (message) {
      case SystemMessage(
        subtype: 'session_created',
        clearContext: true,
        :final sourceSessionId?,
      ):
        _clearNonReplayableToolActionsForSession(sourceSessionId);
      case ResultMessage(subtype: 'stopped'):
        if (sessionId != null) {
          _clearNonReplayableToolActionsForSession(sessionId);
        }
      default:
        break;
    }
  }

  void _clearNonReplayableToolActionsForSession(String sessionId) {
    _inFlightNonReplayableToolActions.removeWhere(
      (action) => action.sessionId == sessionId,
    );
  }

  void _cacheAcceptedInFlightInput(
    ServerMessage message, {
    required String sessionId,
  }) {
    if (message is! InputAckMessage) return;
    if (message.queued == true) return;
    final clientMessageId = message.clientMessageId;
    if (clientMessageId == null || clientMessageId.isEmpty) return;
    final key = 'input:$sessionId:$clientMessageId';
    final input = _inFlightInputMessages[key];
    if (input == null) return;

    final json = jsonDecode(input.toJson()) as Map<String, dynamic>;
    final text = json['text'] as String?;
    if (text == null) return;
    final images = json['images'] as List?;
    if (images != null && images.isNotEmpty) {
      // The ack does not include ImageStore URLs. Let the next history delta
      // fetch the canonical user_input so image-only messages remain visible
      // after leaving and re-entering the running session.
      return;
    }

    _runtimeStore.applyServerMessage(
      sessionId,
      UserInputMessage(
        text: text,
        clientMessageId: clientMessageId,
        imageCount: images?.length ?? 0,
        timestamp: DateTime.now().toUtc().toIso8601String(),
      ),
      historySeq: message.acceptedSeq,
    );
  }

  void _clearInFlightInputMessage(String dedupeKey) {
    final removed = _inFlightInputMessages.remove(dedupeKey);
    if (removed != null && isPersistableOfflineMessage(removed)) {
      unawaited(_persistOfflinePendingMessages());
    }
  }

  void _clearDeliveredDeliveryPendingInput(
    ServerMessage message, {
    required String? sessionId,
  }) {
    if (sessionId == null) return;
    switch (message) {
      case InputAckMessage(:final clientMessageId, :final queued):
        if (clientMessageId == null || queued) return;
        clearDeliveryPendingInput(
          sessionId,
          itemId: 'pending:$clientMessageId',
        );
      case InputRejectedMessage(:final clientMessageId):
        if (clientMessageId == null) return;
        clearDeliveryPendingInput(
          sessionId,
          itemId: 'pending:$clientMessageId',
        );
      case AssistantServerMessage(:final message):
        final isSwarmPostOnly =
            message.content.isNotEmpty &&
            message.content.every(
              (content) =>
                  content is ToolUseContent && content.name == 'SwarmPost',
            );
        if (isSwarmPostOnly) return;
        clearDeliveryPendingInput(sessionId);
      default:
        return;
    }
  }

  void _clearDeliveredInFlightInput(
    ServerMessage message, {
    required String? sessionId,
  }) {
    switch (message) {
      case InputAckMessage(:final clientMessageId) ||
          InputRejectedMessage(:final clientMessageId):
        if (clientMessageId == null) return;
        _clearInFlightInputMessage('input:${sessionId ?? ''}:$clientMessageId');
      case UserInputMessage(:final clientMessageId)
          when clientMessageId != null:
        if (sessionId == null) return;
        _clearInFlightInputMessage('input:$sessionId:$clientMessageId');
      case AssistantServerMessage():
        if (sessionId == null) return;
        final prefix = 'input:$sessionId:';
        for (final key in List<String>.from(_inFlightInputMessages.keys)) {
          if (!key.startsWith(prefix)) continue;
          _clearInFlightInputMessage(key);
          return;
        }
      default:
        return;
    }
  }

  void _requeueInFlightPendingMessages() {
    if (_inFlightPendingMessages.isEmpty) return;
    final messages = List<ClientMessage>.from(_inFlightPendingMessages.values);
    for (final dedupeKey in _inFlightPendingMessages.keys) {
      _inFlightPendingVisibilityTimers.remove(dedupeKey)?.cancel();
      _visibleInFlightPendingKeys.remove(dedupeKey);
    }
    _inFlightPendingMessages.clear();
    var didAdd = false;
    for (final message in messages) {
      didAdd = _addQueuedMessageIfAbsent(message) || didAdd;
    }
    _publishOfflinePendingActions();
    if (didAdd) {
      unawaited(_persistOfflinePendingMessages());
    }
  }

  void _requeueInFlightInputMessages() {
    if (_inFlightInputMessages.isEmpty) return;
    var didRequeue = false;
    for (final entry in List.of(_inFlightInputMessages.entries)) {
      _inFlightInputMessages.remove(entry.key);
      didRequeue = _addQueuedMessageIfAbsent(entry.value) || didRequeue;
    }
    if (didRequeue) {
      _publishOfflinePendingActions();
      unawaited(_persistOfflinePendingMessages());
    }
  }

  void _flushMessageQueue() {
    unawaited(_flushMessageQueueAsync());
  }

  Future<void> _flushMessageQueueAsync() async {
    await _ensureOfflineQueueRestored();
    if (_disposed ||
        _messageQueue.isEmpty ||
        !isConnected ||
        !(_protocolCompatibility?.isCompatible ?? false)) {
      return;
    }
    final bridgeInstanceId = _inputBridgeIdentity;
    if (bridgeInstanceId != null) {
      _bindUnscopedQueuedInputs(bridgeInstanceId);
    }
    final readyToSend = _messageQueue.where((message) {
      if (message.type != 'input') return true;
      return bridgeInstanceId != null &&
          message.originBridgeInstanceId == bridgeInstanceId;
    }).toList();
    if (readyToSend.isEmpty) return;
    final generation = _offlineQueueGeneration;
    _messageQueue.removeWhere(
      (message) =>
          readyToSend.any((candidate) => identical(candidate, message)),
    );
    _flushingMessageQueue.addAll(readyToSend);
    try {
      await _persistOfflinePendingMessages();
      if (generation != _offlineQueueGeneration) return;
      _publishOfflinePendingActions();
      for (final msg in readyToSend) {
        if (generation != _offlineQueueGeneration) return;
        if (msg.type == 'input') {
          final inputKey = offlineMessageDedupeKey(msg);
          if (inputKey != null) {
            _trackInFlightInputMessage(msg);
            try {
              await _persistOfflinePendingMessages(requireSuccess: true);
            } catch (error, stackTrace) {
              logger.warning(
                'Could not persist chat input send attempt',
                error,
                stackTrace,
              );
              _inFlightInputMessages.remove(inputKey);
              _addQueuedMessageIfAbsent(msg);
              _flushingMessageQueue.removeWhere(
                (candidate) => identical(candidate, msg),
              );
              unawaited(_persistOfflinePendingMessages());
              continue;
            }

            if (!identical(_inFlightInputMessages[inputKey], msg)) {
              _flushingMessageQueue.removeWhere(
                (candidate) => identical(candidate, msg),
              );
              await _persistOfflinePendingMessages();
              continue;
            }

            if (generation != _offlineQueueGeneration ||
                !isConnected ||
                _channel == null ||
                !(_protocolCompatibility?.isCompatible ?? false)) {
              _inFlightInputMessages.remove(inputKey);
              _addQueuedMessageIfAbsent(msg);
              _flushingMessageQueue.removeWhere(
                (candidate) => identical(candidate, msg),
              );
              unawaited(_persistOfflinePendingMessages());
              if (generation != _offlineQueueGeneration) return;
              continue;
            }
          }
        }
        if (!_isSupersededRecentSessionsRequest(msg)) send(msg);
        _flushingMessageQueue.removeWhere(
          (candidate) => identical(candidate, msg),
        );
      }
    } finally {
      final unsent = readyToSend.where((message) {
        return _flushingMessageQueue.any(
          (candidate) => identical(candidate, message),
        );
      }).toList();
      if (generation == _offlineQueueGeneration) {
        var didRequeue = false;
        for (final message in unsent) {
          didRequeue = _addQueuedMessageIfAbsent(message) || didRequeue;
        }
        if (didRequeue) {
          _publishOfflinePendingActions();
          unawaited(_persistOfflinePendingMessages());
        }
      }
      for (final message in unsent) {
        _flushingMessageQueue.removeWhere(
          (candidate) => identical(candidate, message),
        );
      }
    }
  }

  /// A queued list request that a newer one has replaced since it was queued.
  ///
  /// The Bridge answers only the last list request it gets. Sent after the
  /// newer one, this older request would be the one answered, and its answer
  /// is dropped here as stale: the list would stay empty until it times out.
  bool _isSupersededRecentSessionsRequest(ClientMessage message) {
    if (message.type != 'list_recent_sessions') return false;
    final json = jsonDecode(message.toJson()) as Map<String, dynamic>;
    final requestId = json['requestId'];
    if (requestId is! String) return false;
    return !_pendingRecentSessionsRequests.values.any(
      (pending) => pending.requestId == requestId,
    );
  }

  Future<void> _ensureOfflineQueueRestored() {
    return _offlineQueueRestore ??= _restoreOfflinePendingMessages();
  }

  OfflinePendingAction? _offlinePendingActionFor(
    ClientMessage message, {
    bool canCancel = true,
  }) {
    final json = jsonDecode(message.toJson()) as Map<String, dynamic>;
    final projectPath = json['projectPath'] as String?;
    if (projectPath == null || projectPath.isEmpty) return null;
    final projectId = json['projectId'] as String?;
    final queuedProjectName = json['projectName'] as String?;
    final currentProjectName = _projectsState.projects
        .where((project) => project.id == projectId)
        .firstOrNull
        ?.name;
    final projectName = currentProjectName ?? queuedProjectName;
    final provider = json['provider'] as String? ?? Provider.claude.value;
    final createdAt = DateTime.now();
    final state = canCancel
        ? OfflinePendingActionState.queuedForReconnect
        : OfflinePendingActionState.processing;
    return switch (message.type) {
      'start' => OfflinePendingAction(
        id: offlinePendingActionId(message),
        kind: OfflinePendingActionKind.start,
        projectPath: projectPath,
        projectId: projectId,
        workspaceProjectName: projectName,
        provider: provider,
        createdAt: createdAt,
        state: state,
        canCancel: canCancel,
      ),
      'resume_session' => OfflinePendingAction(
        id: offlinePendingActionId(message),
        kind: OfflinePendingActionKind.resume,
        projectPath: projectPath,
        projectId: projectId,
        workspaceProjectName: projectName,
        provider: provider,
        createdAt: createdAt,
        state: state,
        canCancel: canCancel,
        sessionId: json['sessionId'] as String?,
      ),
      _ => null,
    };
  }

  void _publishOfflinePendingActions() {
    final actions = <OfflinePendingAction>[];
    final seen = <String>{};
    for (final message in _messageQueue) {
      final action = _offlinePendingActionFor(message);
      if (action == null || !seen.add(action.id)) continue;
      actions.add(action);
    }
    for (final entry in _inFlightPendingMessages.entries) {
      if (!_visibleInFlightPendingKeys.contains(entry.key)) continue;
      final message = entry.value;
      final action = _offlinePendingActionFor(message, canCancel: false);
      if (action == null || !seen.add(action.id)) continue;
      actions.add(action);
    }
    _offlinePendingActions = List.unmodifiable(actions);
    _offlinePendingActionsController.add(_offlinePendingActions);
  }

  Future<void> cancelOfflinePendingAction(String actionId) async {
    await _ensureOfflineQueueRestored();
    _messageQueue.removeWhere((message) {
      final action = _offlinePendingActionFor(message);
      return action?.id == actionId;
    });
    for (final entry in List.of(_inFlightPendingMessages.entries)) {
      final message = entry.value;
      final action = _offlinePendingActionFor(message, canCancel: false);
      if (action?.id == actionId) {
        _clearInFlightPendingMessage(entry.key);
      }
    }
    _publishOfflinePendingActions();
    await _persistOfflinePendingMessages();
  }

  void _clearPendingSessionActionFor(SystemMessage message) {
    final provider = message.provider ?? Provider.claude.value;
    final projectPath = message.projectPath;
    final claudeSessionId = message.claudeSessionId;
    final sourceSessionId = message.sourceSessionId;

    bool matches(ClientMessage pending) {
      final action = _offlinePendingActionFor(pending);
      if (action == null || action.provider != provider) return false;
      if (action.kind == OfflinePendingActionKind.start) return false;
      if (projectPath != null &&
          !samePendingProjectPath(action.projectPath, projectPath)) {
        return false;
      }
      return action.sessionId == claudeSessionId ||
          action.sessionId == sourceSessionId ||
          (claudeSessionId == null && sourceSessionId == null);
    }

    var removed = false;
    for (final entry in List.of(_inFlightPendingMessages.entries)) {
      if (!_shouldClearPendingStartForSessionCreated(
        entry.value,
        provider: provider,
        projectPath: projectPath,
        requestId: message.requestId,
      )) {
        if (!matches(entry.value)) continue;
      }
      _clearInFlightPendingMessage(entry.key);
      removed = true;
      break;
    }
    if (!removed) {
      final before = _messageQueue.length;
      var didRemove = false;
      _messageQueue.removeWhere((pending) {
        if (didRemove) return false;
        if (!_shouldClearPendingStartForSessionCreated(
          pending,
          provider: provider,
          projectPath: projectPath,
          requestId: message.requestId,
        )) {
          if (!matches(pending)) return false;
        }
        didRemove = true;
        return true;
      });
      removed = before != _messageQueue.length;
      if (removed) {
        unawaited(_persistOfflinePendingMessages());
      }
    }
    if (removed) {
      _publishOfflinePendingActions();
    }
  }

  /// A start the Bridge rejected (for example path_not_allowed) never gets a
  /// session_created, so drop its pending action by request id.
  void _clearPendingStartRejectedBy(ErrorMessage message) {
    final requestId = message.requestId;
    if (requestId == null || requestId.isEmpty) return;
    bool matches(ClientMessage pending) {
      final action = _offlinePendingActionFor(pending);
      if (action == null || action.kind != OfflinePendingActionKind.start) {
        return false;
      }
      final json = jsonDecode(pending.toJson()) as Map<String, dynamic>;
      return json['requestId'] == requestId;
    }

    var removed = false;
    for (final entry in List.of(_inFlightPendingMessages.entries)) {
      if (!matches(entry.value)) continue;
      _clearInFlightPendingMessage(entry.key);
      removed = true;
    }
    final before = _messageQueue.length;
    _messageQueue.removeWhere(matches);
    if (before != _messageQueue.length) {
      removed = true;
      unawaited(_persistOfflinePendingMessages());
    }
    if (removed) _publishOfflinePendingActions();
  }

  void _markPendingSessionActionProcessing(SystemMessage message) {
    final sourceSessionId = message.sourceSessionId;
    if (sourceSessionId == null || sourceSessionId.isEmpty) return;
    final provider = message.provider ?? Provider.claude.value;
    final projectPath = message.projectPath;

    for (final entry in _inFlightPendingMessages.entries) {
      final action = _offlinePendingActionFor(entry.value, canCancel: false);
      if (action == null ||
          action.kind != OfflinePendingActionKind.resume ||
          action.provider != provider ||
          action.sessionId != sourceSessionId) {
        continue;
      }
      if (projectPath != null &&
          !compatiblePendingProjectPath(action.projectPath, projectPath)) {
        continue;
      }

      _inFlightPendingVisibilityTimers.remove(entry.key)?.cancel();
      _visibleInFlightPendingKeys.add(entry.key);
      _publishOfflinePendingActions();
      return;
    }
  }

  void _clearFailedResumeAction(SystemMessage message) {
    final sourceSessionId = message.sourceSessionId;
    if (sourceSessionId == null || sourceSessionId.isEmpty) return;
    final provider = message.provider ?? Provider.claude.value;

    bool matches(ClientMessage pending) {
      final action = _offlinePendingActionFor(pending);
      return action?.kind == OfflinePendingActionKind.resume &&
          action?.provider == provider &&
          action?.sessionId == sourceSessionId;
    }

    var removed = false;
    for (final entry in List.of(_inFlightPendingMessages.entries)) {
      if (!matches(entry.value)) continue;
      _clearInFlightPendingMessage(entry.key);
      removed = true;
      break;
    }
    if (!removed) {
      var didRemove = false;
      _messageQueue.removeWhere((pending) {
        if (didRemove || !matches(pending)) return false;
        didRemove = true;
        return true;
      });
      removed = didRemove;
      if (removed) {
        unawaited(_persistOfflinePendingMessages());
      }
    }
    if (removed) {
      _publishOfflinePendingActions();
    }
  }

  bool _shouldClearPendingStartForSessionCreated(
    ClientMessage pending, {
    required String provider,
    required String? projectPath,
    required String? requestId,
  }) {
    final action = _offlinePendingActionFor(pending);
    if (action == null ||
        action.kind != OfflinePendingActionKind.start ||
        action.provider != provider) {
      return false;
    }
    final pendingJson = jsonDecode(pending.toJson()) as Map<String, dynamic>;
    if (requestId != null && pendingJson['requestId'] == requestId) {
      return true;
    }
    if (projectPath == null || projectPath.isEmpty) {
      return true;
    }
    if (compatiblePendingProjectPath(action.projectPath, projectPath)) {
      return true;
    }
    return false;
  }

  void _clearPendingStartActionsForSessions(List<SessionInfo> sessions) {
    // A queued start has not reached the Bridge yet, so an existing session
    // with the same workspace cannot acknowledge it. Only reconcile starts
    // that were actually sent on this connection.
    if (sessions.isEmpty || _inFlightPendingMessages.isEmpty) {
      return;
    }

    bool overlapsActiveSession(
      ClientMessage pending,
      OfflinePendingAction action,
    ) {
      if (action.kind != OfflinePendingActionKind.start) return false;
      final pendingJson = jsonDecode(pending.toJson()) as Map<String, dynamic>;
      final sameProviderSessions = sessions.where((session) {
        final provider = session.provider ?? Provider.claude.value;
        return provider == action.provider;
      }).toList();
      if (sameProviderSessions.isEmpty) return false;
      return sameProviderSessions.any((session) {
        final projectId = pendingJson['projectId'];
        if (projectId is String && projectId.isNotEmpty) {
          return session.workspace?.projectId == projectId;
        }
        return compatiblePendingProjectPath(
          action.projectPath,
          session.projectPath,
        );
      });
    }

    var removed = false;
    for (final entry in List.of(_inFlightPendingMessages.entries)) {
      final action = _offlinePendingActionFor(entry.value, canCancel: false);
      if (action == null || !overlapsActiveSession(entry.value, action)) {
        continue;
      }
      _clearInFlightPendingMessage(entry.key);
      removed = true;
    }

    if (!removed) return;
    _publishOfflinePendingActions();
  }

  Future<void> _restoreOfflinePendingMessages() async {
    final generation = _offlineQueueGeneration;
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = prefs.getStringList(_prefKeyOfflinePendingMessages);
      if (encoded == null || encoded.isEmpty) return;
      if (generation != _offlineQueueGeneration) return;

      final retainedEncoded = <String>[];
      final existingJson = _messageQueue
          .map((message) => message.toJson())
          .toSet();
      final existingDedupeKeys = _messageQueue
          .map(offlineMessageDedupeKey)
          .whereType<String>()
          .toSet();
      existingDedupeKeys.addAll(_inFlightPendingMessages.keys);
      existingDedupeKeys.addAll(_inFlightInputMessages.keys);
      for (final raw in encoded) {
        try {
          final decoded = jsonDecode(raw);
          if (decoded is! Map<String, dynamic>) continue;
          final originBridgeInstanceId =
              decoded.remove(_offlineOriginBridgeField) as String?;
          final messageJson = decoded;
          final isObsoleteWorkspaceStart =
              (messageJson['type'] == 'start' ||
                  messageJson['type'] == 'resume_session') &&
              messageJson['workspaceKind'] == 'projectless';
          if (isObsoleteWorkspaceStart) continue;
          retainedEncoded.add(raw);
          final message = ClientMessage.raw(
            messageJson,
            originBridgeInstanceId: originBridgeInstanceId,
          );
          if (!isPersistableOfflineMessage(message)) continue;
          final dedupeKey = offlineMessageDedupeKey(message);
          final isDuplicate = dedupeKey != null
              ? !existingDedupeKeys.add(dedupeKey)
              : !existingJson.add(message.toJson());
          if (!isDuplicate) {
            if (generation != _offlineQueueGeneration) return;
            _messageQueue.add(message);
          }
        } catch (error, stackTrace) {
          logger.warning(
            'Failed to restore offline pending message',
            error,
            stackTrace,
          );
        }
      }
      if (retainedEncoded.length != encoded.length) {
        if (retainedEncoded.isEmpty) {
          await prefs.remove(_prefKeyOfflinePendingMessages);
        } else {
          await prefs.setStringList(
            _prefKeyOfflinePendingMessages,
            retainedEncoded,
          );
        }
      }
      _publishOfflinePendingActions();
    } catch (error, stackTrace) {
      if (isSharedPreferencesUnavailable(error)) {
        return;
      }
      logger.warning(
        'Failed to load offline pending messages',
        error,
        stackTrace,
      );
    }
  }

  Future<void> _persistOfflinePendingMessages({bool requireSuccess = false}) {
    final persistence = _offlinePendingPersistence.then<void>(
      (_) => _writeOfflinePendingMessages(rethrowErrors: requireSuccess),
      onError: (_, _) =>
          _writeOfflinePendingMessages(rethrowErrors: requireSuccess),
    );
    _offlinePendingPersistence = persistence.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {
        logger.warning(
          'Failed to persist offline pending messages',
          error,
          stackTrace,
        );
      },
    );
    return persistence;
  }

  Future<void> _writeOfflinePendingMessages({
    bool rethrowErrors = false,
  }) async {
    try {
      await _ensureOfflineQueueRestored();
      final pendingByKey = <String, String>{};
      for (final message in [
        ..._messageQueue,
        ..._flushingMessageQueue.where((message) => message.type == 'input'),
        ..._inFlightInputMessages.values,
        ..._inFlightPendingMessages.values,
      ].where(isPersistableOfflineMessage)) {
        final encoded = _encodeOfflinePendingMessage(message);
        pendingByKey[offlineMessageDedupeKey(message) ?? encoded] = encoded;
      }
      final pending = pendingByKey.values.toList();
      final prefs = await SharedPreferences.getInstance();
      if (pending.isEmpty) {
        await prefs.remove(_prefKeyOfflinePendingMessages);
      } else {
        final didPersist = await prefs.setStringList(
          _prefKeyOfflinePendingMessages,
          pending,
        );
        if (!didPersist && rethrowErrors) {
          throw StateError('SharedPreferences did not save queued input');
        }
      }
    } catch (error, stackTrace) {
      if (rethrowErrors) Error.throwWithStackTrace(error, stackTrace);
      logger.warning(
        'Failed to persist offline pending messages',
        error,
        stackTrace,
      );
    }
  }

  String _encodeOfflinePendingMessage(ClientMessage message) {
    if (message.type != 'input' || message.originBridgeInstanceId == null) {
      return message.toJson();
    }
    final json = jsonDecode(message.toJson()) as Map<String, dynamic>;
    json[_offlineOriginBridgeField] = message.originBridgeInstanceId;
    return jsonEncode(json);
  }

  @override
  void requestSessionList() {
    send(ClientMessage.listSessions());
  }

  Future<SessionLinkResolveResult> resolveSessionLink(
    String sessionId, {
    String provider = 'claude',
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final deadline = DateTime.now().add(timeout);
    if (!_prepareSessionLinkConnection()) {
      return const SessionLinkResolveResult.unavailable();
    }
    if (!await _waitForConnection(deadline)) {
      return const SessionLinkResolveResult.unavailable();
    }
    final initialUrl = _lastUrl;
    final initialEpoch = _connectionEpoch;

    var remaining = deadline.difference(DateTime.now());
    if (remaining <= Duration.zero) {
      return const SessionLinkResolveResult.unavailable();
    }
    final firstAttemptTimeout = Duration(
      microseconds: min(
        remaining.inMicroseconds ~/ 2,
        const Duration(seconds: 3).inMicroseconds,
      ),
    );
    final requestId = 'session-link-${++_nextSessionLinkRequestId}';
    final completer = Completer<SessionLinkResolveResult>();
    _pendingSessionLinkResolutions[requestId] = completer;
    send(
      ClientMessage.resolveSessionLink(
        requestId: requestId,
        sessionId: sessionId,
        provider: provider,
      ),
    );
    try {
      // A socket that died while the app was suspended is often only noticed
      // once it is written to. Stop waiting on it as soon as it is gone.
      final firstOutcome = await Future.any<Object>([
        completer.future,
        _sessionLinkSocketLost(initialEpoch, firstAttemptTimeout),
      ]);
      if (firstOutcome is SessionLinkResolveResult) return firstOutcome;

      final currentUrl = _lastUrl;
      if (_intentionalDisconnect ||
          initialUrl == null ||
          currentUrl == null ||
          !sameBridgeTarget(initialUrl, currentUrl)) {
        return const SessionLinkResolveResult.unavailable();
      }

      if (firstOutcome == false) {
        // Still the same open socket. Probe it with an established
        // lightweight request: if it responds, keep waiting for the original
        // resolution instead of replacing a healthy socket whose lookup is
        // merely slow.
        final probeOutcome = await Future.any<Object>([
          completer.future,
          _probeSessionLinkSocket(deadline),
        ]);
        if (probeOutcome is SessionLinkResolveResult) return probeOutcome;
        if (probeOutcome == true) {
          remaining = deadline.difference(DateTime.now());
          if (remaining <= Duration.zero) {
            return const SessionLinkResolveResult.unavailable();
          }
          try {
            return await completer.future.timeout(remaining);
          } on TimeoutException {
            return const SessionLinkResolveResult.unavailable();
          }
        }
      }
    } finally {
      _pendingSessionLinkResolutions.remove(requestId);
      _messageQueue.removeWhere((message) {
        final json = jsonDecode(message.toJson()) as Map<String, dynamic>;
        return json['type'] == 'resolve_session_link' &&
            json['requestId'] == requestId;
      });
    }

    final reconnectUrl = _lastUrl;
    if (_intentionalDisconnect ||
        reconnectUrl == null ||
        !sameBridgeTarget(initialUrl, reconnectUrl)) {
      return const SessionLinkResolveResult.unavailable();
    }
    if (_connectionEpoch == initialEpoch && isConnected) {
      // A connected WebSocket can remain marked open after the app was
      // suspended even though it no longer delivers messages. A timed-out
      // resolution request is safe to retry after replacing that stale socket.
      if (_inFlightNonReplayableToolActions.isNotEmpty) {
        return const SessionLinkResolveResult.unavailable();
      }
      _requeueInFlightInputMessages();
      _requeueInFlightPendingMessages();
      // Other resolutions waiting on this socket notice the replacement and
      // repeat their own request on the new one.
      connect(reconnectUrl);
    } else if (!_prepareSessionLinkConnection()) {
      // The socket closed, or is already being replaced: the request went
      // with it, so it is repeated on the next connection to this Bridge.
      return const SessionLinkResolveResult.unavailable();
    }
    if (!await _waitForConnection(deadline)) {
      return const SessionLinkResolveResult.unavailable();
    }
    final connectedUrl = _lastUrl;
    if (_intentionalDisconnect ||
        connectedUrl == null ||
        !sameBridgeTarget(reconnectUrl, connectedUrl)) {
      return const SessionLinkResolveResult.unavailable();
    }

    remaining = deadline.difference(DateTime.now());
    if (remaining <= Duration.zero) {
      return const SessionLinkResolveResult.unavailable();
    }
    final retryResult = await _requestSessionLinkResolution(
      sessionId,
      provider: provider,
      timeout: remaining,
    );
    return retryResult ?? const SessionLinkResolveResult.unavailable();
  }

  bool _prepareSessionLinkConnection() {
    if (_intentionalDisconnect) return false;
    if (_connectionState == BridgeConnectionState.reconnecting &&
        _lastUrl != null) {
      // A notification tap is an active foreground request, so do not make
      // the user wait for an exponential background reconnect delay.
      connect(_lastUrl!);
      return true;
    }
    ensureConnected();
    return true;
  }

  /// Completes with true once the socket of [epoch] is closed or replaced, or
  /// with false when it is still open after [timeout].
  Future<bool> _sessionLinkSocketLost(int epoch, Duration timeout) async {
    bool lost() => !isConnected || _connectionEpoch != epoch;
    if (lost()) return true;
    try {
      await connectionStatus.firstWhere((_) => lost()).timeout(timeout);
      return true;
    } on TimeoutException {
      return false;
    } on StateError {
      return lost();
    }
  }

  Future<bool> _probeSessionLinkSocket(DateTime deadline) async {
    if (!isConnected || _intentionalDisconnect) return false;
    final remaining = deadline.difference(DateTime.now());
    if (remaining <= Duration.zero) return false;
    final probeTimeout = Duration(
      microseconds: min(
        remaining.inMicroseconds ~/ 3,
        const Duration(seconds: 1).inMicroseconds,
      ),
    );
    if (probeTimeout <= Duration.zero) return false;
    final response = _sessionListController.stream.first;
    send(ClientMessage.listSessions());
    try {
      await response.timeout(probeTimeout);
      return isConnected && !_intentionalDisconnect;
    } on TimeoutException {
      return false;
    } on StateError {
      return false;
    }
  }

  Future<bool> _waitForConnection(DateTime deadline) async {
    if (isConnected) return true;
    final remaining = deadline.difference(DateTime.now());
    if (remaining <= Duration.zero) return false;
    try {
      await connectionStatus
          .firstWhere((state) => state == BridgeConnectionState.connected)
          .timeout(remaining);
    } on TimeoutException {
      return false;
    } on StateError {
      return false;
    }
    return isConnected;
  }

  Future<SessionLinkResolveResult?> _requestSessionLinkResolution(
    String sessionId, {
    required String provider,
    required Duration timeout,
  }) async {
    final requestId = 'session-link-${++_nextSessionLinkRequestId}';
    final completer = Completer<SessionLinkResolveResult>();
    _pendingSessionLinkResolutions[requestId] = completer;
    send(
      ClientMessage.resolveSessionLink(
        requestId: requestId,
        sessionId: sessionId,
        provider: provider,
      ),
    );
    try {
      return await completer.future.timeout(timeout);
    } on TimeoutException {
      return null;
    } finally {
      _pendingSessionLinkResolutions.remove(requestId);
      _messageQueue.removeWhere((message) {
        final json = jsonDecode(message.toJson()) as Map<String, dynamic>;
        return json['type'] == 'resolve_session_link' &&
            json['requestId'] == requestId;
      });
    }
  }

  void _completePendingSessionLinkResolutionsAsUnsupported() {
    _completePendingSessionLinkResolutions(
      const SessionLinkResolveResult.unsupported(),
    );
  }

  void _completePendingSessionLinkResolutions(SessionLinkResolveResult result) {
    final pending = _pendingSessionLinkResolutions.values.toList();
    _pendingSessionLinkResolutions.clear();
    for (final completer in pending) {
      if (!completer.isCompleted) {
        completer.complete(result);
      }
    }
  }

  bool _acceptRecentSessionsResponse(RecentSessionsMessage message) {
    return _acceptRecentSessionsResult(
      requestScope: message.requestScope ?? 'list',
      projectPath: recentSessionsFilterKey(
        projectPath: message.projectPath,
        projectId: message.projectId,
        workspaceKind: message.workspaceKind,
      ),
      offset: message.offset,
      requestId: message.requestId,
    );
  }

  bool _acceptRecentSessionsFailure(ErrorMessage message) {
    return _acceptRecentSessionsResult(
      requestScope: message.requestScope ?? 'list',
      projectPath: recentSessionsFilterKey(
        projectPath: message.path,
        projectId: message.projectId,
        workspaceKind: message.workspaceKind,
      ),
      offset: message.offset,
      requestId: message.requestId,
    );
  }

  bool _acceptRecentSessionsResult({
    required String requestScope,
    required String? projectPath,
    required int? offset,
    required String? requestId,
  }) {
    final scopeKey = recentSessionsScopeKey(
      requestScope: requestScope,
      projectPath: projectPath,
    );
    final pending = _pendingRecentSessionsRequests[scopeKey];
    if (requestId == null) {
      if (pending == null ||
          pending.projectPath != projectPath ||
          pending.offset != offset) {
        return false;
      }
    } else {
      final latestRequestId = _latestRecentSessionsRequestIds[scopeKey];
      if (latestRequestId != null && requestId != latestRequestId) {
        return false;
      }
    }

    if (pending != null &&
        (requestId == null || requestId == pending.requestId)) {
      pending.timeoutTimer?.cancel();
      _pendingRecentSessionsRequests.remove(scopeKey);
    }
    return true;
  }

  void _sendRecentSessionsRequest({
    required int? limit,
    required int? offset,
    required String? projectPath,
    required String requestScope,
    required String? provider,
    required bool? namedOnly,
    required String? searchQuery,
    RecentSessionsExtraFilters? extraFilters,
  }) {
    // Old Bridges ignore unknown fields and would return unfiltered results,
    // so the extra filters are only sent when the capability is advertised.
    final extra = supportsRecentSessionFilters
        ? (extraFilters ?? _currentExtraFilters)
        : RecentSessionsExtraFilters.none;
    final workspaceFilter = decodeWorkspaceFilter(projectPath);
    final scopeKey = recentSessionsScopeKey(
      requestScope: requestScope,
      projectPath: projectPath,
    );
    // Pinned sessions are resolved by the Bridge for first list pages only,
    // unless they define the result set (pinned only).
    final pinnedSessions =
        extra.pinnedOnly || (requestScope != 'project' && (offset ?? 0) == 0)
        ? _pinnedRecentSessionRefs
        : const <RecentSessionRef>[];
    final projectFilters = requestScope != 'project' && projectPath == null
        ? extra.projectKeys.take(recentProjectFilterLimit).toList()
        : const <String>[];
    final pinnedProjects = extra.pinnedOnly
        ? extra.pinnedProjectKeys.take(recentProjectFilterLimit).toList()
        : const <String>[];
    final dateRange = extra.resolveDateRange?.call();
    final modifiedAfter = dateRange?.after ?? extra.modifiedAfter;
    final modifiedBefore = dateRange == null
        ? extra.modifiedBefore
        : dateRange.before;
    if (!supportsRecentSessionFilters &&
        (extraFilters ?? _currentExtraFilters).isActive) {
      // Sent before the Bridge announced its capabilities (e.g. while
      // reconnecting): the filters were dropped, so ask again once known.
      _recentFiltersPendingCapabilities = true;
    }
    // Antigravity conversations join the unfiltered listing only when asked
    // for; the Bridge advertises them when the CLI is installed.
    final includeAntigravity = provider == null && supportsAntigravity;
    if (requestScope == 'list' && (offset ?? 0) == 0) {
      _antigravityAtLastListRequest = supportsAntigravity;
    }
    final queryKey = jsonEncode([
      limit,
      offset,
      projectPath,
      requestScope,
      provider,
      includeAntigravity,
      namedOnly,
      searchQuery,
      [for (final pin in pinnedSessions) '${pin.provider}:${pin.sessionId}'],
      projectFilters,
      modifiedAfter,
      modifiedBefore,
      extra.dateField,
      extra.pinnedOnly,
      pinnedProjects,
      extra.searchContent,
    ]);
    final existing = _pendingRecentSessionsRequests[scopeKey];
    if (existing?.queryKey == queryKey) return;
    existing?.timeoutTimer?.cancel();

    final requestId = 'recent-${++_nextRecentSessionsRequestId}';
    final pending = _PendingRecentSessionsRequest(
      requestId: requestId,
      queryKey: queryKey,
      projectPath: projectPath,
      offset: offset,
      requestScope: requestScope,
    );
    _pendingRecentSessionsRequests[scopeKey] = pending;
    _latestRecentSessionsRequestIds[scopeKey] = requestId;
    send(
      ClientMessage.listRecentSessions(
        limit: limit,
        offset: offset,
        projectPath: workspaceFilter.projectPath,
        projectId: workspaceFilter.projectId,
        workspaceKind: workspaceFilter.workspaceKind,
        requestScope: requestScope,
        requestId: requestId,
        provider: provider,
        includeAntigravity: includeAntigravity,
        namedOnly: namedOnly,
        searchQuery: searchQuery,
        pinnedSessions: pinnedSessions,
        projectFilters: projectFilters.length > 1
            ? [
                for (final key in projectFilters)
                  RecentProjectFilter.fromKey(key),
              ]
            : null,
        modifiedAfter: modifiedAfter,
        modifiedBefore: modifiedBefore,
        dateField: extra.dateField,
        pinnedOnly: extra.pinnedOnly ? true : null,
        pinnedProjects: pinnedProjects.isEmpty
            ? null
            : [
                for (final key in pinnedProjects)
                  RecentProjectFilter.fromKey(key),
              ],
        searchContent: extra.searchContent ? true : null,
      ),
    );
  }

  void _armRecentSessionsRequestTimeout(
    String scopeKey,
    _PendingRecentSessionsRequest pending,
  ) {
    if (pending.timeoutTimer != null) return;
    pending.timeoutTimer = Timer(recentSessionsRequestTimeout, () {
      if (!identical(_pendingRecentSessionsRequests[scopeKey], pending)) {
        return;
      }
      _pendingRecentSessionsRequests.remove(scopeKey);
      if (pending.requestScope != 'project') _appendMode = false;
      final error = ErrorMessage(
        message: 'Recent sessions did not load in time',
        errorCode: 'recent_sessions_failed',
        path: pending.projectPath,
        requestId: pending.requestId,
        requestScope: pending.requestScope,
        offset: pending.offset,
      );
      _taggedMessageController.add((error, null));
      _messageController.add(error);
    });
  }

  void _clearPendingRecentSessionsRequests() {
    for (final pending in _pendingRecentSessionsRequests.values) {
      pending.timeoutTimer?.cancel();
    }
    _pendingRecentSessionsRequests.clear();
  }

  void _clearRecentSessionsRequestState() {
    _clearPendingRecentSessionsRequests();
    _latestRecentSessionsRequestIds.clear();
  }

  Set<String> _queuedRequestIds(String messageType) {
    final requestIds = <String>{};
    for (final message in [..._messageQueue, ..._flushingMessageQueue]) {
      if (message.type != messageType) continue;
      final json = jsonDecode(message.toJson()) as Map<String, dynamic>;
      final requestId = json['requestId'];
      if (requestId is String) requestIds.add(requestId);
    }
    return requestIds;
  }

  Set<String> _queuedProjectPaths(String messageType) {
    final projectPaths = <String>{};
    for (final message in [..._messageQueue, ..._flushingMessageQueue]) {
      if (message.type != messageType) continue;
      final json = jsonDecode(message.toJson()) as Map<String, dynamic>;
      final projectPath = json['projectPath'];
      if (projectPath is String) projectPaths.add(projectPath);
    }
    return projectPaths;
  }

  Set<({String projectPath, String worktreePath})> _queuedWorktreeRemovals() {
    final removals = <({String projectPath, String worktreePath})>{};
    for (final message in [..._messageQueue, ..._flushingMessageQueue]) {
      if (message.type != 'remove_worktree') continue;
      final json = jsonDecode(message.toJson()) as Map<String, dynamic>;
      final projectPath = json['projectPath'];
      final worktreePath = json['worktreePath'];
      if (projectPath is String && worktreePath is String) {
        removals.add((projectPath: projectPath, worktreePath: worktreePath));
      }
    }
    return removals;
  }

  void _markScopedRequestSent(ClientMessage message) {
    if (message.type == 'remove_worktree') {
      final json = jsonDecode(message.toJson()) as Map<String, dynamic>;
      final wireRequestId = json['requestId'];
      String? requestId = wireRequestId is String ? wireRequestId : null;
      if (requestId == null) {
        final projectPath = json['projectPath'];
        final worktreePath = json['worktreePath'];
        final compatible = _pendingWorktreeRemoveRequestsById.entries
            .where(
              (entry) =>
                  entry.value.projectPath == projectPath &&
                  entry.value.worktreePath == worktreePath,
            )
            .toList();
        if (compatible.length == 1) requestId = compatible.single.key;
      }
      if (requestId != null) _armLegacyWorktreeRemoveTimeout(requestId);
      return;
    }
    if (message.type != 'list_recent_sessions' &&
        message.type != 'list_gallery') {
      return;
    }
    final json = jsonDecode(message.toJson()) as Map<String, dynamic>;
    final requestId = json['requestId'];
    if (requestId is! String) return;

    if (message.type == 'list_recent_sessions') {
      for (final entry in _pendingRecentSessionsRequests.entries) {
        if (entry.value.requestId != requestId) continue;
        _armRecentSessionsRequestTimeout(entry.key, entry.value);
        return;
      }
    }

    final pending = _pendingGalleryRequestsById[requestId];
    if (pending != null) _armGalleryRequestTimeout(pending);
  }

  void _clearTransportScopedRequestState() {
    for (final timer in _worktreeRemoveTimeoutTimers.values) {
      timer.cancel();
    }
    _worktreeRemoveTimeoutTimers.clear();
    final queuedRecentRequestIds = _queuedRequestIds('list_recent_sessions');
    for (final entry in _pendingRecentSessionsRequests.entries.toList()) {
      final pending = entry.value;
      if (queuedRecentRequestIds.contains(pending.requestId)) continue;
      pending.timeoutTimer?.cancel();
      _pendingRecentSessionsRequests.remove(entry.key);
      if (_latestRecentSessionsRequestIds[entry.key] == pending.requestId) {
        _latestRecentSessionsRequestIds.remove(entry.key);
      }
    }

    final queuedGalleryRequestIds = _queuedRequestIds('list_gallery');
    for (final pending in _pendingGalleryRequestsById.values.toList()) {
      if (queuedGalleryRequestIds.contains(pending.requestId)) continue;
      pending.timeoutTimer?.cancel();
      _pendingGalleryRequestsById.remove(pending.requestId);
      if (identical(
        _pendingGalleryRequestsByScope[pending.scopeKey],
        pending,
      )) {
        _pendingGalleryRequestsByScope.remove(pending.scopeKey);
      }
    }

    final queuedFileListRequestIds = _queuedRequestIds('list_files');
    final queuedFileListProjectPaths = _queuedProjectPaths('list_files');
    for (final entry in _pendingFileListProjectsByRequestId.entries.toList()) {
      if (queuedFileListRequestIds.contains(entry.key) ||
          queuedFileListProjectPaths.contains(entry.value)) {
        continue;
      }
      _pendingFileListProjectsByRequestId.remove(entry.key);
      if (_latestFileListRequestIdsByProject[entry.value] == entry.key) {
        _latestFileListRequestIdsByProject.remove(entry.value);
      }
    }
    _queuedLegacyFileListProjects.clear();

    final queuedWorktreeListRequestIds = _queuedRequestIds('list_worktrees');
    final queuedWorktreeListProjectPaths = _queuedProjectPaths(
      'list_worktrees',
    );
    for (final entry
        in _pendingWorktreeListProjectsByRequestId.entries.toList()) {
      if (queuedWorktreeListRequestIds.contains(entry.key) ||
          queuedWorktreeListProjectPaths.contains(entry.value)) {
        continue;
      }
      _pendingWorktreeListProjectsByRequestId.remove(entry.key);
      if (_latestWorktreeListRequestIdsByProject[entry.value] == entry.key) {
        _latestWorktreeListRequestIdsByProject.remove(entry.value);
      }
    }
    _queuedLegacyWorktreeListProjects.clear();

    final queuedWorktreeRemoveRequestIds = _queuedRequestIds('remove_worktree');
    final queuedWorktreeRemovals = _queuedWorktreeRemovals();
    for (final entry in _pendingWorktreeRemoveRequestsById.entries.toList()) {
      if (queuedWorktreeRemoveRequestIds.contains(entry.key) ||
          queuedWorktreeRemovals.contains(entry.value)) {
        continue;
      }
      _pendingWorktreeRemoveRequestsById.remove(entry.key);
    }
    _queuedLegacyWorktreeRemoveRequests.clear();
  }

  void requestRecentSessions({int? limit, int? offset, String? projectPath}) {
    if (offset == null || offset == 0) {
      _appendMode = false;
    }
    _sendRecentSessionsRequest(
      limit: limit,
      offset: offset,
      projectPath: projectPath,
      requestScope: 'list',
      provider: _currentProvider,
      namedOnly: _currentNamedOnly,
      searchQuery: _currentSearchQuery,
    );
  }

  /// Offset of the next list page. Antigravity rows are merged into the
  /// first unfiltered page only and are not part of the Claude/Codex paging,
  /// so they must not shift it.
  int get recentSessionsPagingOffset => _currentProvider == null
      ? _recentSessions.where((s) => !isMergedAntigravityRecent(s)).length
      : _recentSessions.length;

  /// Whether [session] is an Antigravity row merged into an unfiltered list.
  bool isMergedAntigravityRecent(RecentSession session) =>
      _currentProvider == null &&
      session.provider == Provider.antigravity.value;

  /// Load the next page of recent sessions (append mode).
  void loadMoreRecentSessions({
    int pageSize = 20,
    String? projectPath,
    int? offset,
    String requestScope = 'list',
  }) {
    final requestedProjectPath = projectPath ?? _currentProjectFilter;
    if (requestScope != 'project') _appendMode = true;
    _sendRecentSessionsRequest(
      limit: pageSize,
      offset: offset ?? recentSessionsPagingOffset,
      projectPath: requestedProjectPath,
      requestScope: requestScope,
      provider: _currentProvider,
      namedOnly: _currentNamedOnly,
      searchQuery: _currentSearchQuery,
    );
  }

  /// Switch project filter: fetches from offset 0 for the new project.
  /// Old sessions remain visible until the server response arrives.
  void switchProjectFilter(String? projectPath, {int pageSize = 20}) {
    _currentProjectFilter = projectPath;
    _appendMode = false;
    _sendRecentSessionsRequest(
      limit: pageSize,
      offset: 0,
      projectPath: projectPath,
      requestScope: 'list',
      provider: _currentProvider,
      namedOnly: _currentNamedOnly,
      searchQuery: _currentSearchQuery,
    );
  }

  /// Switch all filters at once and re-fetch from offset 0.
  ///
  /// [extraFilters] carries the filters gated by
  /// [supportsRecentSessionFilters]; they persist for later pages and
  /// project-scoped requests until the next switch.
  void switchFilter({
    String? projectPath,
    String? provider,
    bool? namedOnly,
    String? searchQuery,
    int pageSize = 20,
    RecentSessionsExtraFilters extraFilters = RecentSessionsExtraFilters.none,
  }) {
    _currentProjectFilter = projectPath;
    _currentProvider = provider;
    _currentNamedOnly = namedOnly;
    _currentSearchQuery = searchQuery;
    _currentExtraFilters = extraFilters;
    _appendMode = false;
    _sendRecentSessionsRequest(
      limit: pageSize,
      offset: 0,
      projectPath: projectPath,
      requestScope: 'list',
      provider: provider,
      namedOnly: namedOnly,
      searchQuery: searchQuery,
    );
  }

  @override
  void requestSessionHistory(String sessionId) {
    final snapshot = _runtimeStore.snapshot(sessionId);
    if (snapshot.messages.isNotEmpty) {
      _pendingHistoryDeltaSinceSeq[sessionId] = snapshot.cachedHistorySeq;
      send(
        ClientMessage.getHistoryDelta(
          sessionId,
          sinceSeq: snapshot.cachedHistorySeq,
        ),
      );
      return;
    }
    send(ClientMessage.getHistory(sessionId));
  }

  void requestSessionContext(String sessionId) {
    if (supportsSessionContext) {
      send(ClientMessage.getSessionContext(sessionId));
      return;
    }
    requestSessionList();
  }

  void refreshBranch(String sessionId) {
    send(ClientMessage.refreshBranch(sessionId));
  }

  void requestMessageImages({
    required String claudeSessionId,
    required String messageUuid,
  }) {
    send(
      ClientMessage.getMessageImages(
        claudeSessionId: claudeSessionId,
        messageUuid: messageUuid,
      ),
    );
  }

  void resumeSession(
    String sessionId,
    String projectPath, {
    String? permissionMode,
    String? executionMode,
    String? approvalPolicy,
    String? approvalsReviewer,
    String? codexPermissionsMode,
    bool? planMode,
    String? effort,
    bool? claudeFastMode,
    bool? claudeUltracode,
    int? maxTurns,
    double? maxBudgetUsd,
    String? fallbackModel,
    bool? forkSession,
    bool? persistSession,
    String? profile,
    String? provider,
    String? sandboxMode,
    String? model,
    String? modelReasoningEffort,
    String? serviceTier,
    bool? networkAccessEnabled,
    String? webSearchMode,
    List<String>? additionalWritableRoots,
    String? projectId,
    String? projectName,
    String? workspaceKind,
    String? resumeRequestId,
  }) {
    send(
      ClientMessage.resumeSession(
        sessionId,
        projectPath,
        permissionMode: permissionMode,
        executionMode: executionMode,
        approvalPolicy: approvalPolicy,
        approvalsReviewer: approvalsReviewer,
        codexPermissionsMode: codexPermissionsMode,
        planMode: planMode,
        effort: effort,
        claudeFastMode: claudeFastMode,
        claudeUltracode: claudeUltracode,
        maxTurns: maxTurns,
        maxBudgetUsd: maxBudgetUsd,
        fallbackModel: fallbackModel,
        forkSession: forkSession,
        persistSession: persistSession,
        profile: profile,
        provider: provider,
        sandboxMode: sandboxMode,
        model: model,
        modelReasoningEffort: modelReasoningEffort,
        serviceTier: serviceTier,
        networkAccessEnabled: networkAccessEnabled,
        webSearchMode: webSearchMode,
        additionalWritableRoots: additionalWritableRoots,
        projectId: projectId,
        projectName: projectName,
        workspaceKind: workspaceKind,
        resumeRequestId: resumeRequestId,
      ),
    );
  }

  Future<bool> updateOfflinePendingInput({
    required String sessionId,
    required String clientMessageId,
    required String text,
    List<Map<String, String>>? skills,
    List<Map<String, String>>? mentions,
  }) async {
    await _ensureOfflineQueueRestored();
    var updated = false;
    for (var i = 0; i < _messageQueue.length; i++) {
      final json =
          jsonDecode(_messageQueue[i].toJson()) as Map<String, dynamic>;
      if (json['type'] != 'input' ||
          json['sessionId'] != sessionId ||
          json['clientMessageId'] != clientMessageId) {
        continue;
      }
      json['text'] = text;
      if (skills != null && skills.isNotEmpty) {
        json['skills'] = skills;
        json['skill'] = skills.first;
      } else {
        json.remove('skills');
        json.remove('skill');
      }
      if (mentions != null && mentions.isNotEmpty) {
        json['mentions'] = mentions;
      } else {
        json.remove('mentions');
      }
      _messageQueue[i] = ClientMessage.raw(
        json,
        originBridgeInstanceId: _messageQueue[i].originBridgeInstanceId,
      );
      updated = true;
      break;
    }
    if (!updated) return false;
    _publishOfflinePendingActions();
    await _persistOfflinePendingMessages();
    return true;
  }

  Future<bool> cancelOfflinePendingInput({
    required String sessionId,
    required String clientMessageId,
  }) async {
    await _ensureOfflineQueueRestored();
    final removedMessages = <ClientMessage>[];
    _messageQueue.removeWhere((message) {
      final json = jsonDecode(message.toJson()) as Map<String, dynamic>;
      final shouldRemove =
          json['type'] == 'input' &&
          json['sessionId'] == sessionId &&
          json['clientMessageId'] == clientMessageId;
      if (shouldRemove) removedMessages.add(message);
      return shouldRemove;
    });
    if (removedMessages.isEmpty) return false;
    _publishOfflinePendingActions();
    await _persistOfflinePendingMessages();
    return true;
  }

  @override
  void stopSession(String sessionId) {
    send(ClientMessage.stopSession(sessionId));
    clearExplorerHistory(sessionId);
    _sessionStoppedController.add(sessionId);
    clearDiffImageCache();
  }

  ExplorerHistorySnapshot getExplorerHistory(String sessionId) {
    return _runtimeStore.getExplorerHistory(sessionId);
  }

  List<ServerMessage> cachedSessionMessages(String sessionId) {
    return _runtimeStore.messages(sessionId);
  }

  /// Whether the cached window lacks older messages (Bridge or app trim).
  bool cachedSessionOlderHistoryAvailable(String sessionId) {
    return _runtimeStore.snapshot(sessionId).olderHistoryAvailable;
  }

  String? cachedSessionProjectPath(String sessionId) {
    return _runtimeStore.snapshot(sessionId).projectPath;
  }

  SessionInfo? cachedSessionContext(String sessionId) {
    return _runtimeStore.snapshot(sessionId).sessionContext ??
        _sessions.where((session) => session.id == sessionId).firstOrNull;
  }

  Set<String> respondedToolUseIds(String sessionId) =>
      Set.unmodifiable(_respondedToolUseIds[sessionId] ?? const {});

  void markToolUseResponded(String sessionId, String toolUseId) {
    final ids = _respondedToolUseIds.putIfAbsent(sessionId, () => <String>{});
    ids.add(toolUseId);
    if (ids.length > 512) ids.remove(ids.first);
  }

  @override
  int cachedSessionHistorySeq(String sessionId) {
    return _runtimeStore.cachedHistorySeq(sessionId);
  }

  void setExplorerHistory(
    String sessionId, {
    required String currentPath,
    required List<String> recentPeekedFiles,
  }) {
    final normalizedPath = currentPath.trim();
    final normalizedFiles = recentPeekedFiles
        .map((file) => file.trim())
        .where((file) => file.isNotEmpty)
        .take(10)
        .toList();
    if (normalizedPath.isEmpty && normalizedFiles.isEmpty) {
      _runtimeStore.setExplorerHistory(
        sessionId,
        currentPath: '',
        recentPeekedFiles: const [],
      );
      return;
    }
    _runtimeStore.setExplorerHistory(
      sessionId,
      currentPath: normalizedPath,
      recentPeekedFiles: normalizedFiles,
    );
  }

  void migrateExplorerHistory(String fromSessionId, String toSessionId) {
    _runtimeStore.migrateSession(fromSessionId, toSessionId);
  }

  /// For forks: keep the source session's cache and only carry over the
  /// explorer state.
  void copyExplorerHistory(String fromSessionId, String toSessionId) {
    _runtimeStore.copyExplorerHistory(fromSessionId, toSessionId);
  }

  void clearExplorerHistory(String sessionId) {
    _runtimeStore.clearSession(sessionId);
    _respondedToolUseIds.remove(sessionId);
  }

  /// Rename a session. For running sessions, [sessionId] is the bridge id.
  /// For recent sessions, include [provider], [providerSessionId], and [projectPath].
  void renameSession({
    required String sessionId,
    String? name,
    String? provider,
    String? providerSessionId,
    String? projectPath,
  }) {
    send(
      ClientMessage.renameSession(
        sessionId: sessionId,
        name: name,
        provider: provider,
        providerSessionId: providerSessionId,
        projectPath: projectPath,
      ),
    );
  }

  void archiveSession({
    required String sessionId,
    required String provider,
    required String projectPath,
  }) {
    send(
      ClientMessage.archiveSession(
        sessionId: sessionId,
        provider: provider,
        projectPath: projectPath,
      ),
    );
  }

  void requestProjectHistory() {
    send(ClientMessage.listProjectHistory());
  }

  void requestProjects() {
    send(ClientMessage.listProjects());
  }

  void createProject({required String name, required List<String> rootPaths}) {
    send(ClientMessage.createProject(name: name, rootPaths: rootPaths));
  }

  void updateProject({
    required String projectId,
    required String name,
    required List<String> rootPaths,
  }) {
    send(
      ClientMessage.updateProject(
        projectId: projectId,
        name: name,
        rootPaths: rootPaths,
      ),
    );
  }

  void removeProject(String projectId) {
    send(ClientMessage.removeProject(projectId: projectId));
  }

  void requestDebugBundle(
    String sessionId, {
    int? traceLimit,
    bool includeDiff = true,
  }) {
    send(
      ClientMessage.getDebugBundle(
        sessionId,
        traceLimit: traceLimit,
        includeDiff: includeDiff,
      ),
    );
  }

  void requestUsage({bool refreshAntigravity = false}) {
    send(ClientMessage.getUsage(refreshAntigravity: refreshAntigravity));
  }

  void requestPromptHistorySync({
    required String clientId,
    String? clientName,
    int? sinceRevision,
  }) {
    send(
      ClientMessage.syncPromptHistory(
        clientId: clientId,
        clientName: clientName,
        sinceRevision: sinceRevision,
      ),
    );
  }

  void removeProjectHistory(String path) {
    send(ClientMessage.removeProjectHistory(path));
  }

  /// Requests the open pull requests or issues of [projectPath]'s GitHub
  /// repository and returns the request id to match the result against.
  ///
  /// The answer arrives on [messages] as a [GitHubListResultMessage], or as an
  /// `unsupported_message` [ErrorMessage] from a Bridge that predates it.
  String requestGitHubList({
    required String projectPath,
    required GitHubItemKind kind,
  }) {
    final requestId = createProjectRequestId('github-list');
    send(
      ClientMessage.githubList(
        projectPath: projectPath,
        kind: kind,
        requestId: requestId,
      ),
    );
    return requestId;
  }

  /// Requests one page of the project's commit history.
  ///
  /// The answer arrives on [messages] as a [GitLogResultMessage], or as an
  /// `unsupported_message` [ErrorMessage] from a Bridge that predates it.
  String requestGitLog({required String projectPath, int? limit, int? skip}) {
    final requestId = createProjectRequestId('git-history-log');
    send(
      ClientMessage.gitLog(
        projectPath: projectPath,
        limit: limit,
        skip: skip,
        requestId: requestId,
      ),
    );
    return requestId;
  }

  /// Requests the diff of one commit; answered by a
  /// [GitCommitDiffResultMessage] on [messages].
  String requestGitCommitDiff({
    required String projectPath,
    required String commit,
  }) {
    // Not 'git-commit-diff': its ids would match the 'git-commit' family in
    // _routeProjectRequestError and surface as a failed commit.
    final requestId = createProjectRequestId('git-history-diff');
    send(
      ClientMessage.gitCommitDiff(
        projectPath: projectPath,
        commit: commit,
        requestId: requestId,
      ),
    );
    return requestId;
  }

  /// Lists the global AI settings files; answered by an
  /// [AiSettingsListMessage] on [messages].
  String requestAiSettingsList() {
    final requestId = createProjectRequestId('ai-settings');
    send(ClientMessage.listAiSettings(requestId: requestId));
    return requestId;
  }

  /// Loads a file for editing; answered by a [FileEditContentMessage] on
  /// [messages], or by an `unsupported_message` [ErrorMessage] from a Bridge
  /// that predates the editor.
  ///
  /// With [aiSettings], [projectPath] is an AI settings folder from
  /// [AiSettingsRoot.path] instead of a project.
  String requestFileForEdit({
    required String projectPath,
    required String filePath,
    bool aiSettings = false,
  }) {
    final requestId = createProjectRequestId('edit-read');
    send(
      ClientMessage.readFileForEdit(
        projectPath: projectPath,
        filePath: filePath,
        requestId: requestId,
        aiSettings: aiSettings,
      ),
    );
    return requestId;
  }

  /// Saves a file from the editor; answered by a [WriteFileResultMessage].
  String requestWriteFile({
    required String projectPath,
    required String filePath,
    required String content,
    required String baseSha256,
    bool aiSettings = false,
  }) {
    final requestId = createProjectRequestId('edit-write');
    send(
      ClientMessage.writeFile(
        projectPath: projectPath,
        filePath: filePath,
        content: content,
        baseSha256: baseSha256,
        requestId: requestId,
        aiSettings: aiSettings,
      ),
    );
    return requestId;
  }

  /// Requests the body and latest comments of one pull request or issue.
  String requestGitHubItem({
    required String projectPath,
    required GitHubItemKind kind,
    required int number,
  }) {
    final requestId = createProjectRequestId('github-item');
    send(
      ClientMessage.githubItem(
        projectPath: projectPath,
        kind: kind,
        number: number,
        requestId: requestId,
      ),
    );
    return requestId;
  }

  void requestWorktreeList(String projectPath) {
    final requestId = createProjectRequestId('worktree-list');
    if (!supportsProjectRequestCorrelation &&
        _pendingWorktreeListProjectsByRequestId.isNotEmpty) {
      _queuedLegacyWorktreeListProjects[projectPath] = requestId;
      return;
    }
    _sendWorktreeListRequest(projectPath, requestId);
  }

  void _sendWorktreeListRequest(String projectPath, String requestId) {
    final previous = _latestWorktreeListRequestIdsByProject[projectPath];
    if (previous != null) {
      _pendingWorktreeListProjectsByRequestId.remove(previous);
    }
    _pendingWorktreeListProjectsByRequestId[requestId] = projectPath;
    _latestWorktreeListRequestIdsByProject[projectPath] = requestId;
    send(
      ClientMessage.listWorktrees(
        projectPath,
        requestId: projectRequestIdForWire(requestId),
      ),
    );
  }

  void _dispatchNextLegacyWorktreeListRequest() {
    if (_pendingWorktreeListProjectsByRequestId.isNotEmpty ||
        _queuedLegacyWorktreeListProjects.isEmpty) {
      return;
    }
    final next = _queuedLegacyWorktreeListProjects.entries.first;
    _queuedLegacyWorktreeListProjects.remove(next.key);
    _sendWorktreeListRequest(next.key, next.value);
  }

  void removeWorktree(String projectPath, String worktreePath) {
    final requestId = createProjectRequestId('worktree-remove');
    final request = (projectPath: projectPath, worktreePath: worktreePath);
    if (!supportsProjectRequestCorrelation &&
        _legacyWorktreeRemoveFamilyQuarantined) {
      _messageController.add(
        WorktreeRemovedMessage(
          projectPath: projectPath,
          requestId: requestId,
          worktreePath: worktreePath,
          error:
              'Worktree removal is unavailable on this connection after a '
              'previous request timed out. Reconnect or update the Bridge '
              'and retry.',
        ),
      );
      return;
    }
    if (!supportsProjectRequestCorrelation &&
        _pendingWorktreeRemoveRequestsById.isNotEmpty) {
      _queuedLegacyWorktreeRemoveRequests[requestId] = request;
      return;
    }
    _sendWorktreeRemoveRequest(requestId, request);
  }

  void _sendWorktreeRemoveRequest(
    String requestId,
    ({String projectPath, String worktreePath}) request,
  ) {
    _pendingWorktreeRemoveRequestsById[requestId] = request;
    send(
      ClientMessage.removeWorktree(
        request.projectPath,
        request.worktreePath,
        requestId: projectRequestIdForWire(requestId),
      ),
    );
  }

  void _armLegacyWorktreeRemoveTimeout(String requestId) {
    if (supportsProjectRequestCorrelation ||
        !_pendingWorktreeRemoveRequestsById.containsKey(requestId) ||
        _worktreeRemoveTimeoutTimers.containsKey(requestId)) {
      return;
    }
    _worktreeRemoveTimeoutTimers[requestId] = Timer(
      legacyWorktreeRemoveRequestTimeout,
      () {
        _worktreeRemoveTimeoutTimers.remove(requestId);
        final pending = _pendingWorktreeRemoveRequestsById.remove(requestId);
        if (pending == null) return;
        _messageController.add(
          WorktreeRemovedMessage(
            projectPath: pending.projectPath,
            requestId: requestId,
            worktreePath: pending.worktreePath,
            error: 'Worktree removal did not complete in time. Please retry.',
          ),
        );
        if (supportsProjectRequestCorrelation) {
          _dispatchNextLegacyWorktreeRemoveRequest();
        } else {
          _quarantineLegacyWorktreeRemoveFamily();
        }
      },
    );
  }

  void _quarantineLegacyWorktreeRemoveFamily() {
    _legacyWorktreeRemoveFamilyQuarantined = true;
    final queued = _queuedLegacyWorktreeRemoveRequests.entries.toList();
    _queuedLegacyWorktreeRemoveRequests.clear();
    for (final entry in queued) {
      _messageController.add(
        WorktreeRemovedMessage(
          projectPath: entry.value.projectPath,
          requestId: entry.key,
          worktreePath: entry.value.worktreePath,
          error:
              'Worktree removal was not sent because the previous request '
              'timed out. Reconnect or update the Bridge and retry.',
        ),
      );
    }
  }

  void _dispatchNextLegacyWorktreeRemoveRequest() {
    if (_pendingWorktreeRemoveRequestsById.isNotEmpty ||
        _queuedLegacyWorktreeRemoveRequests.isEmpty) {
      return;
    }
    final next = _queuedLegacyWorktreeRemoveRequests.entries.first;
    _queuedLegacyWorktreeRemoveRequests.remove(next.key);
    _sendWorktreeRemoveRequest(next.key, next.value);
  }

  WorktreeListMessage? _acceptWorktreeListResponse(
    WorktreeListMessage response,
  ) {
    final resolved = resolvePendingProjectResponse(
      responseProjectPath: response.projectPath,
      responseRequestId: response.requestId,
      pendingProjectsByRequestId: _pendingWorktreeListProjectsByRequestId,
      latestRequestIdsByProject: _latestWorktreeListRequestIdsByProject,
    );
    if (resolved == null) return null;
    final replacementRequestId = _queuedLegacyWorktreeListProjects.remove(
      resolved.projectPath,
    );
    if (replacementRequestId != null) {
      _sendWorktreeListRequest(resolved.projectPath, replacementRequestId);
      return null;
    }
    final accepted = WorktreeListMessage(
      projectPath: resolved.projectPath,
      requestId: resolved.requestId,
      worktrees: response.worktrees,
      mainBranch: response.mainBranch,
      error: response.error,
    );
    _dispatchNextLegacyWorktreeListRequest();
    return accepted;
  }

  WorktreeRemovedMessage? _acceptWorktreeRemovedResponse(
    WorktreeRemovedMessage response,
  ) {
    final requestId = response.requestId;
    String? projectPath = response.projectPath;
    String? acceptedRequestId = requestId;
    if (requestId != null) {
      final pending = _pendingWorktreeRemoveRequestsById[requestId];
      if (pending == null ||
          (projectPath != null && projectPath != pending.projectPath) ||
          response.worktreePath != pending.worktreePath) {
        return null;
      }
      _pendingWorktreeRemoveRequestsById.remove(requestId);
      _worktreeRemoveTimeoutTimers.remove(requestId)?.cancel();
      projectPath = pending.projectPath;
    } else {
      final compatible = _pendingWorktreeRemoveRequestsById.entries
          .where(
            (entry) =>
                (projectPath == null ||
                    entry.value.projectPath == projectPath) &&
                entry.value.worktreePath == response.worktreePath,
          )
          .toList();
      if (compatible.length != 1) return null;
      acceptedRequestId = compatible.single.key;
      projectPath = compatible.single.value.projectPath;
      _pendingWorktreeRemoveRequestsById.remove(acceptedRequestId);
      _worktreeRemoveTimeoutTimers.remove(acceptedRequestId)?.cancel();
    }
    final accepted = WorktreeRemovedMessage(
      projectPath: projectPath,
      requestId: acceptedRequestId,
      worktreePath: response.worktreePath,
      error: response.error,
    );
    _dispatchNextLegacyWorktreeRemoveRequest();
    return accepted;
  }

  _GalleryScopeState _galleryScopeState({
    required String? projectPath,
    required String? sessionId,
  }) {
    final key = galleryScopeKey(projectPath: projectPath, sessionId: sessionId);
    return _galleryScopeStates.putIfAbsent(
      key,
      () => _GalleryScopeState(projectPath: projectPath, sessionId: sessionId),
    );
  }

  bool _acceptGalleryResponse(GalleryListMessage message) {
    _PendingGalleryRequest? pending;
    final requestId = message.requestId;
    if (requestId != null) {
      pending = _pendingGalleryRequestsById[requestId];
    } else if (_pendingGalleryRequestsById.length == 1) {
      pending = _pendingGalleryRequestsById.values.single;
    }
    if (pending == null ||
        !identical(_pendingGalleryRequestsByScope[pending.scopeKey], pending)) {
      return false;
    }
    final responseProjectPath = requestId == null
        ? message.projectPath ?? pending.projectPath
        : message.projectPath;
    final responseSessionId = requestId == null
        ? message.sessionId ?? pending.sessionId
        : message.sessionId;
    if (pending.projectPath != responseProjectPath ||
        pending.sessionId != responseSessionId) {
      return false;
    }

    pending.timeoutTimer?.cancel();
    _pendingGalleryRequestsById.remove(pending.requestId);
    _pendingGalleryRequestsByScope.remove(pending.scopeKey);
    if (pending.projectPath == null && pending.sessionId == null) {
      _galleryImages = message.images;
      _galleryController.add(_galleryImages);
    } else {
      final state = _galleryScopeState(
        projectPath: pending.projectPath,
        sessionId: pending.sessionId,
      );
      state.images = message.images;
      state.controller.add(state.images);
    }
    return true;
  }

  void _applyGalleryNewImage(GalleryImage image) {
    _galleryImages = prependGalleryImage(_galleryImages, image);
    _galleryController.add(_galleryImages);
    for (final state in _galleryScopeStates.values) {
      final matchesProject =
          state.projectPath == null || state.projectPath == image.projectPath;
      final matchesSession =
          state.sessionId == null || state.sessionId == image.sessionId;
      if (!matchesProject || !matchesSession) continue;
      state.images = prependGalleryImage(state.images, image);
      state.controller.add(state.images);
    }
  }

  void _clearPendingGalleryRequests() {
    for (final pending in _pendingGalleryRequestsById.values) {
      pending.timeoutTimer?.cancel();
    }
    _pendingGalleryRequestsById.clear();
    _pendingGalleryRequestsByScope.clear();
  }

  void requestGallery({String? projectPath, String? sessionId}) {
    final scopeKey = galleryScopeKey(
      projectPath: projectPath,
      sessionId: sessionId,
    );
    if (_pendingGalleryRequestsByScope.containsKey(scopeKey)) return;
    if (projectPath != null || sessionId != null) {
      _galleryScopeState(projectPath: projectPath, sessionId: sessionId);
    }

    final requestId = 'gallery-${++_nextGalleryRequestId}';
    final pending = _PendingGalleryRequest(
      requestId: requestId,
      scopeKey: scopeKey,
      projectPath: projectPath,
      sessionId: sessionId,
    );
    _pendingGalleryRequestsById[requestId] = pending;
    _pendingGalleryRequestsByScope[scopeKey] = pending;
    send(
      ClientMessage.listGallery(
        projectPath: projectPath,
        sessionId: sessionId,
        requestId: requestId,
      ),
    );
  }

  void _armGalleryRequestTimeout(_PendingGalleryRequest pending) {
    if (pending.timeoutTimer != null) return;
    pending.timeoutTimer = Timer(galleryRequestTimeout, () {
      final scopeKey = pending.scopeKey;
      if (!identical(_pendingGalleryRequestsByScope[scopeKey], pending)) {
        return;
      }
      _pendingGalleryRequestsById.remove(pending.requestId);
      _pendingGalleryRequestsByScope.remove(scopeKey);
      final error = ErrorMessage(
        message: 'Gallery did not load in time',
        errorCode: 'gallery_failed',
        path: pending.projectPath,
        sessionId: pending.sessionId,
        requestId: pending.requestId,
      );
      _taggedMessageController.add((error, null));
      _messageController.add(error);
    });
  }

  void requestWindowList() {
    send(ClientMessage.listWindows());
  }

  String takeScreenshot({
    required String mode,
    int? windowId,
    required String projectPath,
    String? sessionId,
  }) {
    final requestId = createProjectRequestId('screenshot');
    send(
      ClientMessage.takeScreenshot(
        mode: mode,
        windowId: windowId,
        projectPath: projectPath,
        sessionId: sessionId,
        requestId: projectRequestIdForWire(requestId),
      ),
    );
    return requestId;
  }

  @override
  void requestFileList(String projectPath) {
    requestProjectFileList(projectPath);
  }

  String requestProjectFileList(String projectPath) {
    final requestId = createProjectRequestId('file-list');
    if (!supportsProjectRequestCorrelation &&
        _pendingFileListProjectsByRequestId.isNotEmpty) {
      _queuedLegacyFileListProjects[projectPath] = requestId;
      return requestId;
    }
    _sendProjectFileListRequest(projectPath, requestId);
    return requestId;
  }

  void _sendProjectFileListRequest(String projectPath, String requestId) {
    _pendingFileListProjectsByRequestId[requestId] = projectPath;
    final previous = _latestFileListRequestIdsByProject[projectPath];
    if (previous != null) {
      _pendingFileListProjectsByRequestId.remove(previous);
    }
    _latestFileListRequestIdsByProject[projectPath] = requestId;
    send(
      ClientMessage.listFiles(
        projectPath,
        requestId: projectRequestIdForWire(requestId),
      ),
    );
  }

  void _dispatchNextLegacyFileListRequest() {
    if (_pendingFileListProjectsByRequestId.isNotEmpty ||
        _queuedLegacyFileListProjects.isEmpty) {
      return;
    }
    final next = _queuedLegacyFileListProjects.entries.first;
    _queuedLegacyFileListProjects.remove(next.key);
    _sendProjectFileListRequest(next.key, next.value);
  }

  _FileListScopeState _fileListScopeState(String projectPath) =>
      _fileListScopeStates.putIfAbsent(
        projectPath,
        () => _FileListScopeState(projectPath),
      );

  FileListMessage? _acceptFileListResponse(FileListMessage response) {
    final resolved = resolvePendingProjectResponse(
      responseProjectPath: response.projectPath,
      responseRequestId: response.requestId,
      pendingProjectsByRequestId: _pendingFileListProjectsByRequestId,
      latestRequestIdsByProject: _latestFileListRequestIdsByProject,
    );
    if (resolved == null) return null;
    final replacementRequestId = _queuedLegacyFileListProjects.remove(
      resolved.projectPath,
    );
    if (replacementRequestId != null) {
      _sendProjectFileListRequest(resolved.projectPath, replacementRequestId);
      return null;
    }
    final accepted = FileListMessage(
      projectPath: resolved.projectPath,
      requestId: resolved.requestId,
      files: response.files,
      ignoredFiles: response.ignoredFiles,
      modifiedAt: response.modifiedAt,
      totalFiles: response.totalFiles,
      truncated: response.truncated,
      error: response.error,
    );
    _dispatchNextLegacyFileListRequest();
    return accepted;
  }

  @override
  void requestDirectoryListing(
    String path, {
    String? requestId,
    bool includeHidden = false,
  }) {
    send(
      ClientMessage.listDirectory(
        path,
        requestId: requestId,
        includeHidden: includeHidden,
      ),
    );
  }

  @override
  void interrupt(String sessionId, {bool retract = false}) {
    send(ClientMessage.interrupt(sessionId: sessionId, retract: retract));
  }

  void registerPushToken({
    required String token,
    required String platform,
    required String requestId,
    String? locale,
    bool? privacyMode,
  }) {
    send(
      ClientMessage.pushRegister(
        token: token,
        platform: platform,
        requestId: requestId,
        locale: locale,
        privacyMode: privacyMode,
      ),
    );
  }

  void unregisterPushToken(String token) {
    send(ClientMessage.pushUnregister(token));
  }

  /// Publishes the cached session list and keeps the per-session runtime
  /// snapshots in lockstep with every live metadata patch.
  void _publishSessionList() {
    for (final session in _sessions) {
      _runtimeStore.applySessionContext(session);
    }
    _sessionListController.add(_sessions);
  }

  /// Update the cached [_sessions] list when a [StatusMessage] arrives,
  /// so the session list screen reflects the change in real-time.
  void _patchSessionStatus(String sessionId, ProcessStatus status) {
    final statusStr = switch (status) {
      ProcessStatus.starting => 'starting',
      ProcessStatus.idle => 'idle',
      ProcessStatus.running => 'running',
      ProcessStatus.waitingApproval => 'waiting_approval',
      ProcessStatus.compacting => 'compacting',
    };
    final idx = _sessions.indexWhere((s) => s.id == sessionId);
    if (idx < 0) return;
    final current = _sessions[idx];
    if (current.status == statusStr && current.pendingPermission == null) {
      return;
    }
    // Non-blocking prompts stay actionable after the session returns to idle.
    final shouldClear = shouldClearPendingInputForStatus(
      status: statusStr,
      pendingInput: current.pendingPermission,
    );
    _sessions = List.of(_sessions)
      ..[idx] = current.copyWith(
        status: statusStr,
        clearPermission: shouldClear,
      );
    _publishSessionList();
  }

  /// Attach a [PermissionRequestMessage] to the cached session for real-time
  /// display. The server also includes this in session_list responses, but
  /// this method provides instant UI feedback without waiting for the next
  /// session_list refresh.
  void _patchSessionPendingInput(
    String sessionId,
    PermissionRequestMessage permission,
  ) {
    final idx = _sessions.indexWhere((s) => s.id == sessionId);
    if (idx < 0) return;
    final currentPendingInput = _sessions[idx].pendingPermission;
    if (!shouldReplacePendingInput(
      currentInput: currentPendingInput,
      incomingInput: permission,
    )) {
      return;
    }
    _sessions = List.of(_sessions)
      ..[idx] = _sessions[idx].copyWith(pendingPermission: permission);
    _publishSessionList();
  }

  void _patchSessionPermissionMode(
    String sessionId,
    String permissionMode, {
    String? provider,
    String? executionMode,
    bool? planMode,
    String? approvalPolicy,
    String? approvalsReviewer,
    String? codexPermissionsMode,
  }) {
    final idx = _sessions.indexWhere((s) => s.id == sessionId);
    if (idx < 0) return;
    final current = _sessions[idx];
    _patchSessionModes(
      sessionId,
      permissionMode: permissionMode,
      executionMode:
          executionModeFromRaw(executionMode)?.value ??
          deriveExecutionMode(
            provider: provider ?? current.provider,
            executionMode: executionMode,
            permissionMode: permissionMode,
            approvalPolicy: approvalPolicy ?? current.codexApprovalPolicy,
          ).value,
      planMode:
          planMode ??
          derivePlanMode(planMode: planMode, permissionMode: permissionMode),
      approvalPolicy: approvalPolicy,
      approvalsReviewer: approvalsReviewer,
      codexPermissionsMode: codexPermissionsMode,
    );
  }

  void patchSessionModes(
    String sessionId, {
    required String permissionMode,
    required String executionMode,
    required bool planMode,
    String? approvalPolicy,
    String? approvalsReviewer,
    String? codexPermissionsMode,
  }) {
    _patchSessionModes(
      sessionId,
      permissionMode: permissionMode,
      executionMode: executionMode,
      planMode: planMode,
      approvalPolicy: approvalPolicy,
      approvalsReviewer: approvalsReviewer,
      codexPermissionsMode: codexPermissionsMode,
    );
  }

  void _patchSessionModes(
    String sessionId, {
    required String permissionMode,
    required String executionMode,
    required bool planMode,
    String? approvalPolicy,
    String? approvalsReviewer,
    String? codexPermissionsMode,
  }) {
    final idx = _sessions.indexWhere((s) => s.id == sessionId);
    if (idx < 0) return;
    final current = _sessions[idx];
    if (current.permissionMode == permissionMode &&
        current.executionMode == executionMode &&
        current.planMode == planMode &&
        (codexPermissionsMode == null ||
            current.codexPermissionsMode == codexPermissionsMode) &&
        (approvalsReviewer == null ||
            current.codexApprovalsReviewer == approvalsReviewer)) {
      return;
    }
    _sessions = List.of(_sessions)
      ..[idx] = current.copyWith(
        permissionMode: permissionMode,
        executionMode: executionMode,
        planMode: planMode,
        codexApprovalPolicy: approvalPolicy ?? current.codexApprovalPolicy,
        codexApprovalsReviewer:
            approvalsReviewer ?? current.codexApprovalsReviewer,
        codexPermissionsMode:
            codexPermissionsMode ?? current.codexPermissionsMode,
      );
    _publishSessionList();
  }

  void _patchSessionSystemSettings(String sessionId, SystemMessage message) {
    final idx = _sessions.indexWhere((s) => s.id == sessionId);
    if (idx < 0) return;
    final current = _sessions[idx];
    final codexModel = sanitizeCodexModelName(message.model);
    final antigravityMode = message.antigravity?.permissionMode;
    _sessions = List.of(_sessions)
      ..[idx] = current.copyWith(
        permissionMode:
            antigravityMode?.value ??
            message.permissionMode ??
            current.permissionMode,
        executionMode: message.executionMode ?? current.executionMode,
        planMode: antigravityMode != null
            ? antigravityMode == PermissionMode.plan
            : (message.planMode ?? current.planMode),
        model: message.provider == Provider.claude.value ? message.model : null,
        codexApprovalPolicy: resolveCodexApprovalPolicy(
          approvalPolicy: message.approvalPolicy ?? current.codexApprovalPolicy,
          executionMode: message.executionMode ?? current.executionMode,
        ),
        codexApprovalsReviewer:
            message.approvalsReviewer ?? current.codexApprovalsReviewer,
        codexPermissionsMode:
            message.codexPermissionsMode ?? current.codexPermissionsMode,
        codexSandboxMode: message.provider == Provider.codex.value
            ? (message.sandboxMode ?? current.codexSandboxMode)
            : current.codexSandboxMode,
        codexModel: message.provider == Provider.codex.value
            ? (codexModel ?? current.codexModel)
            : current.codexModel,
        codexModelReasoningEffort:
            message.modelReasoningEffort ?? current.codexModelReasoningEffort,
        codexServiceTier:
            message.provider == Provider.codex.value &&
                message.serviceTier != null
            ? codexSpeedFromRaw(message.serviceTier).value
            : current.codexServiceTier,
        codexNetworkAccessEnabled:
            message.networkAccessEnabled ?? current.codexNetworkAccessEnabled,
        codexWebSearchMode: message.webSearchMode ?? current.codexWebSearchMode,
        antigravitySettings: message.antigravity,
      );
    _publishSessionList();
  }

  /// Update the cached lastMessage when an [AssistantMessage] arrives so the
  /// session list card shows the latest response in real-time.
  void _patchSessionLastMessage(String sessionId, AssistantMessage message) {
    final idx = _sessions.indexWhere((s) => s.id == sessionId);
    if (idx < 0) return;
    final current = _sessions[idx];
    final messageModel = sanitizeCodexModelName(message.model) ?? '';
    final text = message.content
        .map(assistantContentPreviewText)
        .where((text) => text.isNotEmpty)
        .join(' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final shouldPatchModel =
        current.provider == Provider.codex.value &&
        messageModel.isNotEmpty &&
        messageModel != current.codexModel;
    if (text.isEmpty && !shouldPatchModel) return;
    final preview = text.length > 100 ? text.substring(0, 100) : text;
    _sessions = List.of(_sessions)
      ..[idx] = current.copyWith(
        lastMessage: text.isNotEmpty ? preview : null,
        codexModel: shouldPatchModel ? messageModel : null,
      );
    _publishSessionList();
  }

  /// Clear pending permission from a cached session after the user has
  /// acted on it (approve/reject/answer). Provides instant UI feedback
  /// without waiting for the server status change.
  void clearSessionPendingInput(String sessionId) {
    final idx = _sessions.indexWhere((s) => s.id == sessionId);
    if (idx < 0) return;
    _sessions = List.of(_sessions)
      ..[idx] = _sessions[idx].copyWith(clearPermission: true);
    _publishSessionList();
  }

  void patchSessionCodexModel(
    String sessionId,
    String model, {
    String? modelReasoningEffort,
  }) {
    final idx = _sessions.indexWhere((s) => s.id == sessionId);
    if (idx < 0) return;
    final current = _sessions[idx];
    if (current.codexModel == model &&
        (modelReasoningEffort == null ||
            current.codexModelReasoningEffort == modelReasoningEffort)) {
      return;
    }
    _sessions = List.of(_sessions)
      ..[idx] = current.copyWith(
        codexModel: model,
        codexModelReasoningEffort:
            modelReasoningEffort ?? current.codexModelReasoningEffort,
      );
    _publishSessionList();
  }

  void patchSessionCodexSpeed(String sessionId, String serviceTier) {
    final idx = _sessions.indexWhere((s) => s.id == sessionId);
    if (idx < 0) return;
    final current = _sessions[idx];
    if (current.codexServiceTier == serviceTier) return;
    _sessions = List.of(_sessions)
      ..[idx] = current.copyWith(codexServiceTier: serviceTier);
    _publishSessionList();
  }

  void _patchSessionBackgroundTaskCount(
    String sessionId,
    List<BackgroundTaskInfo> tasks,
  ) {
    final idx = _sessions.indexWhere((s) => s.id == sessionId);
    if (idx < 0) return;
    final count = tasks.length;
    final agentCount = tasks.where((task) => task.isAgent).length;
    final current = _sessions[idx];
    if (current.backgroundTaskCount == count &&
        current.backgroundAgentCount == agentCount) {
      return;
    }
    _sessions = List.of(_sessions)
      ..[idx] = current.copyWith(
        backgroundTaskCount: count,
        backgroundAgentCount: agentCount,
      );
    _publishSessionList();
  }

  void _patchSessionQueuedInput(String sessionId, QueuedInputItem? item) {
    final idx = _sessions.indexWhere((s) => s.id == sessionId);
    if (idx < 0) return;
    _sessions = List.of(_sessions)
      ..[idx] = _sessions[idx].copyWith(
        queuedInput: item,
        clearQueuedInput: item == null,
      );
    _publishSessionList();
  }

  List<SessionInfo> _applyLocalDeliveryPendingInputs(
    List<SessionInfo> sessions,
  ) {
    return sessions.map((session) {
      final pending = deliveryPendingInputForSession(session.id);
      if (pending == null) return session;
      return session.copyWith(queuedInput: pending);
    }).toList();
  }

  void patchSessionPermissionMode(String sessionId, String permissionMode) {
    _patchSessionPermissionMode(sessionId, permissionMode);
  }

  void patchSessionSandboxMode(String sessionId, String sandboxMode) {
    final idx = _sessions.indexWhere((s) => s.id == sessionId);
    if (idx < 0) return;
    final current = _sessions[idx];
    if (current.codexSandboxMode == sandboxMode) return;
    _sessions = List.of(_sessions)
      ..[idx] = current.copyWith(codexSandboxMode: sandboxMode);
    _publishSessionList();
  }

  @override
  Stream<ServerMessage> messagesForSession(String sessionId) {
    return _taggedMessageController.stream
        .where((pair) => pair.$2 == sessionId)
        .map((pair) => pair.$1);
  }

  /// Try to auto-connect using saved preferences.
  ///
  /// [apiKey] should be provided from [FlutterSecureStorage] via
  /// [MachineManagerService]. Falls back to legacy [SharedPreferences]
  /// for migration.
  Future<bool> autoConnect({
    String? apiKey,
    bool Function()? shouldConnect,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (shouldConnect?.call() == false) return false;
    final url = prefs.getString(_prefKeyUrl);
    if (url == null || url.isEmpty) return false;

    // Prefer caller-provided apiKey (from SecureStorage), fall back to
    // legacy SharedPreferences value for backward compatibility.
    final effectiveApiKey = apiKey ?? prefs.getString(_prefKeyApiKey);

    var connectUrl = url;
    if (effectiveApiKey != null && effectiveApiKey.isNotEmpty) {
      final sep = connectUrl.contains('?') ? '&' : '?';
      connectUrl = '$connectUrl${sep}token=$effectiveApiKey';
    }

    // Migrate: remove legacy plaintext API key from SharedPreferences.
    if (prefs.containsKey(_prefKeyApiKey)) {
      await prefs.remove(_prefKeyApiKey);
    }

    if (shouldConnect?.call() == false) return false;
    connect(connectUrl);
    return true;
  }

  /// Save connection URL to preferences.
  ///
  /// API keys are stored separately via [FlutterSecureStorage] in
  /// [MachineManagerService], not in [SharedPreferences].
  Future<void> savePreferences(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKeyUrl, url);
    // API key is no longer stored in SharedPreferences (plaintext).
    // It is managed by MachineManagerService via FlutterSecureStorage.
    // Clean up any legacy value.
    if (prefs.containsKey(_prefKeyApiKey)) {
      await prefs.remove(_prefKeyApiKey);
    }
  }

  /// Check if the Bridge server is reachable via /health endpoint.
  /// Returns the health JSON on success, null on failure.
  static Future<Map<String, dynamic>?> checkHealth(String wsUrl) async {
    try {
      final uri = Uri.tryParse(wsUrl);
      if (uri == null) return null;
      final scheme = uri.scheme == 'wss' ? 'https' : 'http';
      final healthUrl =
          '${formatUriOrigin(scheme: scheme, host: uri.host, port: uri.hasPort ? uri.port : null)}/health';
      final response = await http
          .get(Uri.parse(healthUrl))
          .timeout(const Duration(seconds: 3));
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Upload an image to the gallery from base64 data.
  /// Returns the GalleryImage on success, null on failure.
  Future<GalleryImage?> uploadImageBase64({
    required String base64Data,
    required String mimeType,
    required String projectPath,
    String? sessionId,
  }) async {
    final baseUrl = httpBaseUrl;
    if (baseUrl == null) return null;

    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/api/gallery/upload'),
            headers: {'Content-Type': 'application/json', ...bridgeAuthHeaders},
            body: jsonEncode({
              'base64': base64Data,
              'mimeType': mimeType,
              'projectPath': projectPath,
              'sessionId': ?sessionId,
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 201) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final imageJson = json['image'] as Map<String, dynamic>;
        return GalleryImage.fromJson(imageJson);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Delete a gallery image by ID.
  /// Returns true on success, false on failure.
  /// On success, immediately removes the image from the local cache
  /// and pushes the updated list to [galleryStream].
  Future<bool> deleteGalleryImage(String id) async {
    final baseUrl = httpBaseUrl;
    if (baseUrl == null) return false;

    try {
      final response = await http
          .delete(
            Uri.parse('$baseUrl/api/gallery/$id'),
            headers: bridgeAuthHeaders,
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        _galleryImages = _galleryImages.where((img) => img.id != id).toList();
        _galleryController.add(_galleryImages);
        for (final state in _galleryScopeStates.values) {
          final remaining = state.images
              .where((image) => image.id != id)
              .toList();
          if (remaining.length == state.images.length) continue;
          state.images = remaining;
          state.controller.add(state.images);
        }
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Verify WebSocket health and reconnect if the connection is stale.
  ///
  /// Call this when the app returns to foreground — iOS may silently kill
  /// background WebSocket connections without triggering [onDone]/[onError].
  ///
  /// Android keeps running the reconnect loop in the background while the OS
  /// blocks the app's network, so a resume can land on a handshake whose SYN
  /// is stuck in kernel retransmission (up to ~2 minutes) or on a backoff
  /// timer of up to [_maxReconnectDelay] seconds. Both are replaced with a
  /// fresh attempt instead of making the user wait them out.
  void ensureConnected() {
    if (_intentionalDisconnect || _lastUrl == null) return;
    // Waiting for the user to re-pair; resuming must not retry the old key.
    if (_authRejection != null) return;
    if (_connectionState == BridgeConnectionState.connected) {
      // The channel may appear "connected" but the underlying socket is dead.
      // A non-null closeCode means the socket has already been closed.
      if (_channel?.closeCode != null) {
        _scheduleReconnect();
      }
    } else if (_connectionState == BridgeConnectionState.disconnected) {
      connect(_lastUrl!);
    } else if (_connectionState == BridgeConnectionState.reconnecting) {
      _reconnectAttempt = 0;
      connect(_lastUrl!);
    } else if (_connectionState == BridgeConnectionState.connecting) {
      final startedAt = _connectAttemptStartedAt;
      if (startedAt == null ||
          DateTime.now().difference(startedAt) >= staleConnectAttemptAge) {
        _reconnectAttempt = 0;
        connect(_lastUrl!);
      }
    }
  }

  void disconnect() {
    _connectionEpoch++;
    _intentionalDisconnect = true;
    _setAuthRejection(null);
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _requeueInFlightInputMessages();
    _channelSub?.cancel();
    _channelSub = null;
    _channel?.sink.close();
    _channel = null;
    _setBridgeConnectionState(BridgeConnectionState.disconnected);
    _clearBridgeScopedState(
      clearOfflineQueue: true,
      preserveQueuedInputs: true,
    );
    final disconnectCallback = onDisconnect;
    if (disconnectCallback != null) {
      unawaited(Future<void>.sync(disconnectCallback));
    }
  }

  // ---------------------------------------------------------------------------
  // Diff image cache
  // ---------------------------------------------------------------------------

  /// Retrieve cached image bytes for a diff file.
  DiffImageCacheEntry? getDiffImageCache(String projectPath, String filePath) =>
      _diffImageCache[diffImageCacheKey(projectPath, filePath)];

  /// Store image bytes in the diff cache.
  void setDiffImageCache(
    String projectPath,
    String filePath,
    DiffImageCacheEntry entry,
  ) {
    _diffImageCache[diffImageCacheKey(projectPath, filePath)] = entry;
  }

  /// Clear all cached diff images.
  void clearDiffImageCache() => _diffImageCache.clear();

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _connectionEpoch++;
    _intentionalDisconnect = true;
    // Invalidate suspended flushes without deleting the durable offline queue.
    _offlineQueueGeneration++;
    _completePendingSessionLinkResolutions(
      const SessionLinkResolveResult.unavailable(),
    );
    _reconnectTimer?.cancel();
    _clearRecentSessionsRequestState();
    _clearPendingGalleryRequests();
    for (final timer in _worktreeRemoveTimeoutTimers.values) {
      timer.cancel();
    }
    _worktreeRemoveTimeoutTimers.clear();
    for (final timer in _inFlightPendingVisibilityTimers.values) {
      timer.cancel();
    }
    _inFlightPendingVisibilityTimers.clear();
    for (final timer in _deliveryPendingVisibilityTimers.values) {
      timer.cancel();
    }
    _deliveryPendingVisibilityTimers.clear();
    _deliveryPendingInputs.clear();
    _channelSub?.cancel();
    _channelSub = null;
    _channel?.sink.close();
    _channel = null;
    _messageController.close();
    _taggedMessageController.close();
    _connectionController.close();
    _authRejectionController.close();
    _sessionListController.close();
    _sessionStoppedController.close();
    _recentSessionsController.close();
    _galleryController.close();
    for (final state in _galleryScopeStates.values) {
      state.controller.close();
    }
    _galleryScopeStates.clear();
    _fileListController.close();
    _fileListMessageController.close();
    for (final state in _fileListScopeStates.values) {
      state.controller.close();
    }
    _fileListScopeStates.clear();
    _projectHistoryController.close();
    _projectsController.close();
    _codexAutoReviewPolicyController.close();
    _recentFiltersAvailableController.close();
    _antigravityAvailabilityController.close();
    _diffResultController.close();
    _diffImageResultController.close();
    _worktreeListController.close();
    _windowListController.close();
    _screenshotResultController.close();
    _offlinePendingActionsController.close();
    _debugBundleController.close();
    _usageController.close();
    _antigravityCatalogController.close();
    _backupResultController.close();
    _restoreResultController.close();
    _backupInfoController.close();
    _promptHistorySyncController.close();
    _promptHistoryMutationController.close();
    _promptHistoryStatusController.close();
    _pinsController.close();
    _sharedStateController.close();
    _sharedStateReadyController.close();
    // Git Operations
    _gitStageResultController.close();
    _gitUnstageResultController.close();
    _gitUnstageHunksResultController.close();
    _gitCommitResultController.close();
    _gitPushResultController.close();
    _gitBranchesResultController.close();
    _gitCreateBranchResultController.close();
    _gitCheckoutBranchResultController.close();
    _gitRevertFileResultController.close();
    _gitRevertHunksResultController.close();
    _gitFetchResultController.close();
    _gitPullResultController.close();
    _gitStatusResultController.close();
    _gitRemoteStatusResultController.close();
    clearDiffImageCache();
  }
}

class _DeliveryPendingInputState {
  _DeliveryPendingInputState(this.item);

  final QueuedInputItem item;
  bool visible = false;
}

/// Recent session filters gated by `recent_sessions_filters_v1`.
@immutable
class RecentSessionsExtraFilters {
  /// Project filter keys, sent as `projectFilters` when two or more are
  /// selected and the request has no single `projectPath`.
  final List<String> projectKeys;
  final String? modifiedAfter;
  final String? modifiedBefore;

  /// Resolves the period when a request is sent, so presets such as "today"
  /// follow the clock on later pages and refreshes. Overrides
  /// [modifiedAfter] / [modifiedBefore] when set.
  final ({String? after, String? before}) Function()? resolveDateRange;
  final String? dateField;
  final bool pinnedOnly;

  /// Pinned (favorite) project keys, sent as `pinnedProjects` with
  /// [pinnedOnly].
  final List<String> pinnedProjectKeys;
  final bool searchContent;

  const RecentSessionsExtraFilters({
    this.projectKeys = const [],
    this.modifiedAfter,
    this.modifiedBefore,
    this.resolveDateRange,
    this.dateField,
    this.pinnedOnly = false,
    this.pinnedProjectKeys = const [],
    this.searchContent = false,
  });

  static const none = RecentSessionsExtraFilters();

  /// Whether any filter here changes the result set.
  bool get isActive =>
      projectKeys.isNotEmpty ||
      modifiedAfter != null ||
      modifiedBefore != null ||
      resolveDateRange != null ||
      pinnedOnly ||
      searchContent;
}

/// The Bridge rejects `projectFilters` / `pinnedProjects` over this size.
const recentProjectFilterLimit = 100;

class _PendingRecentSessionsRequest {
  _PendingRecentSessionsRequest({
    required this.requestId,
    required this.queryKey,
    required this.projectPath,
    required this.offset,
    required this.requestScope,
  });

  final String requestId;
  final String queryKey;
  final String? projectPath;
  final int? offset;
  final String requestScope;
  Timer? timeoutTimer;
}

class _GalleryScopeState {
  _GalleryScopeState({required this.projectPath, required this.sessionId});

  final String? projectPath;
  final String? sessionId;
  final StreamController<List<GalleryImage>> controller =
      StreamController<List<GalleryImage>>.broadcast();
  List<GalleryImage> images = const [];
}

class _FileListScopeState {
  _FileListScopeState(this.projectPath);

  final String projectPath;
  final StreamController<FileListMessage> controller =
      StreamController<FileListMessage>.broadcast();
  FileListMessage message = const FileListMessage(files: []);
}

class _PendingGalleryRequest {
  _PendingGalleryRequest({
    required this.requestId,
    required this.scopeKey,
    required this.projectPath,
    required this.sessionId,
  });

  final String requestId;
  final String scopeKey;
  final String? projectPath;
  final String? sessionId;
  Timer? timeoutTimer;
}

/// Cached diff image data for a single file.
class DiffImageCacheEntry {
  final int? oldSize;
  final int? newSize;
  final Uint8List? oldBytes;
  final Uint8List? newBytes;

  const DiffImageCacheEntry({
    this.oldSize,
    this.newSize,
    this.oldBytes,
    this.newBytes,
  });
}
