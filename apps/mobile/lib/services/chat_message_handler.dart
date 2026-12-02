import '../core/logger.dart';
import '../models/messages.dart';
import '../utils/codex_plan_update.dart';
import '../utils/request_user_input.dart';
import '../widgets/bubbles/swarm_post_card.dart';
import 'session_pending_input_state.dart';
import '../widgets/slash_command_sheet.dart'
    show
        SlashCommand,
        SlashCommandCategory,
        buildAtPlugin,
        buildDollarApp,
        buildDollarSkill,
        buildSlashCommand,
        buildSlashSkill,
        knownCommands;

/// Side effects that the widget layer must execute after a state update.
enum ChatSideEffect {
  heavyHaptic,
  mediumHaptic,
  lightHaptic,
  notifyApprovalRequired,
  notifyAskQuestion,
  notifySessionComplete,
  notifyGoalProgress,
  notifyGoalComplete,
  notifyGoalBlocked,
  notifyGoalBudgetLimited,
  notifyGoalUsageLimited,
  collapseToolResults,
  clearPlanFeedback,
}

/// Unknown future notification kinds must not imply success.
ChatSideEffect? goalNotificationEffect(String? kind) => switch (kind) {
  'goal_progress' => ChatSideEffect.notifyGoalProgress,
  'goal_complete' => ChatSideEffect.notifyGoalComplete,
  'goal_blocked' => ChatSideEffect.notifyGoalBlocked,
  'goal_budget_limited' => ChatSideEffect.notifyGoalBudgetLimited,
  'goal_usage_limited' => ChatSideEffect.notifyGoalUsageLimited,
  _ => null,
};

/// Result of processing a single [ServerMessage].
class ChatStateUpdate {
  final ProcessStatus? status;
  final PermissionMode? permissionMode;
  final ExecutionMode? executionMode;
  final CodexApprovalPolicy? codexApprovalPolicy;
  final String? codexApprovalsReviewer;
  final CodexPermissionsMode? codexPermissionsMode;
  final String? codexModel;
  final ReasoningEffort? codexModelReasoningEffort;
  final CodexSpeed? codexSpeed;
  final String? claudeModel;
  final ClaudeEffort? claudeEffort;
  final bool? claudeFastMode;
  final bool? claudeUltracode;

  /// The Claude settings fields are a full snapshot (null = default), not a
  /// partial update.
  final bool replaceClaudeSettings;

  /// Antigravity session settings. Always the whole object (current and
  /// selectable models / modes), so it replaces the previous one.
  final AntigravitySettings? antigravitySettings;
  final bool? planMode;
  final List<ChatEntry> entriesToAdd;
  final List<ChatEntry> entriesToPrepend;
  final String? pendingToolUseId;
  final PermissionRequestMessage? pendingPermission;
  final String? askToolUseId;
  final Map<String, dynamic>? askInput;
  final double? costDelta;
  final bool? inPlanMode;
  final List<SlashCommand>? slashCommands;
  final QueuedInputItem? queuedInput;
  final bool clearQueuedInput;
  final List<BackgroundTaskInfo>? backgroundTasks;
  final bool resetPending;
  final bool resetAsk;
  final bool resetStreaming;
  final bool markUserMessagesSent;
  final bool markUserMessagesFailed;
  final String? userStatusClientMessageId;
  final String? projectPath;

  /// When true, messages transition to [MessageStatus.queued] instead of
  /// [MessageStatus.sent].  The server accepted the message but the agent was
  /// busy — an interrupt has been triggered and the message will be processed
  /// on the next turn.
  final bool markUserMessagesQueued;
  final Set<ChatSideEffect> sideEffects;
  final String? claudeSessionId;

  /// Tool use IDs that should be hidden from display (replaced by a summary).
  final Set<String> toolUseIdsToHide;

  /// When true, [entriesToAdd] replaces all non-past-history entries instead of
  /// appending. Used by [_handleHistory] so that repeated history loads do not
  /// duplicate messages.
  final bool replaceEntries;

  /// UUID update for an existing user entry. When the SDK echoes back a
  /// user_input with a UUID, we update the locally-added UserChatEntry rather
  /// than creating a duplicate.
  final ({
    String text,
    String uuid,
    String? clientMessageId,
    int imageCount,
    List<String> imageUrls,
    String? timestamp,
  })?
  userUuidUpdate;

  const ChatStateUpdate({
    this.status,
    this.permissionMode,
    this.executionMode,
    this.codexApprovalPolicy,
    this.codexApprovalsReviewer,
    this.codexPermissionsMode,
    this.codexModel,
    this.codexModelReasoningEffort,
    this.codexSpeed,
    this.claudeModel,
    this.claudeEffort,
    this.claudeFastMode,
    this.claudeUltracode,
    this.replaceClaudeSettings = false,
    this.antigravitySettings,
    this.planMode,
    this.entriesToAdd = const [],
    this.entriesToPrepend = const [],
    this.pendingToolUseId,
    this.pendingPermission,
    this.askToolUseId,
    this.askInput,
    this.costDelta,
    this.inPlanMode,
    this.slashCommands,
    this.queuedInput,
    this.clearQueuedInput = false,
    this.backgroundTasks,
    this.resetPending = false,
    this.resetAsk = false,
    this.resetStreaming = false,
    this.markUserMessagesSent = false,
    this.markUserMessagesFailed = false,
    this.userStatusClientMessageId,
    this.projectPath,
    this.markUserMessagesQueued = false,
    this.sideEffects = const {},
    this.claudeSessionId,
    this.toolUseIdsToHide = const {},
    this.replaceEntries = false,
    this.userUuidUpdate,
  });
}

/// How the app reacts when the Bridge returns `unsupported_message` for a
/// client message type it does not recognise.
enum UnsupportedAction {
  /// Silently log — no UI impact (default for background / auto features).
  suppress,

  /// Show an amber "Bridge update required" warning bubble.
  showUpdateHint,
}

/// Per-message-type overrides.  Types **not** listed here default to
/// [UnsupportedAction.suppress].
const _unsupportedActions = <String, UnsupportedAction>{
  // User-initiated actions that visibly fail if unsupported:
  'rewind': UnsupportedAction.showUpdateHint,
  'rewind_dry_run': UnsupportedAction.showUpdateHint,
  'fork': UnsupportedAction.showUpdateHint,
  'handoff_session': UnsupportedAction.showUpdateHint,
  'take_screenshot': UnsupportedAction.showUpdateHint,
  'archive_session': UnsupportedAction.showUpdateHint,
  'read_file': UnsupportedAction.showUpdateHint,
  'steer_queued_input': UnsupportedAction.showUpdateHint,
  'discard_session_messages': UnsupportedAction.showUpdateHint,
  'set_codex_model': UnsupportedAction.showUpdateHint,
  'set_codex_speed': UnsupportedAction.showUpdateHint,
  'set_claude_settings': UnsupportedAction.showUpdateHint,
  'set_antigravity_model': UnsupportedAction.showUpdateHint,
  'set_antigravity_settings': UnsupportedAction.showUpdateHint,
  // The new-session sheet falls back to its fixed choices on its own.
  'get_antigravity_catalog': UnsupportedAction.suppress,
  'set_goal': UnsupportedAction.showUpdateHint,
  'set_codex_recovery': UnsupportedAction.showUpdateHint,
  'cancel_codex_recovery': UnsupportedAction.showUpdateHint,
  'clear_goal': UnsupportedAction.showUpdateHint,
  'mutate_prompt_history': UnsupportedAction.showUpdateHint,
  'install_tool_suggestion': UnsupportedAction.showUpdateHint,
  // Git Operations (Phase 1-3)
  'git_stage': UnsupportedAction.showUpdateHint,
  'git_unstage': UnsupportedAction.showUpdateHint,
  'git_unstage_hunks': UnsupportedAction.showUpdateHint,
  'git_commit': UnsupportedAction.showUpdateHint,
  'git_push': UnsupportedAction.showUpdateHint,
  'git_branches': UnsupportedAction.showUpdateHint,
  'git_create_branch': UnsupportedAction.showUpdateHint,
  'git_checkout_branch': UnsupportedAction.showUpdateHint,
  'git_revert_hunks': UnsupportedAction.showUpdateHint,
};

/// Processes [ServerMessage]s into [ChatStateUpdate]s.
///
/// Pure logic — no Flutter dependencies. Tracks streaming and thinking state
/// internally so the widget only needs to apply the returned updates.
class ChatMessageHandler {
  final pendingInputs = PendingUserInputQueue();
  String currentThinkingText = '';
  StreamingChatEntry? currentStreaming;

  /// Whether a git_not_available tip has been shown in this session.
  /// Used to suppress duplicate git errors in the chat stream.
  bool _gitTipShown = false;

  /// Last observed process status, used to reset streaming buffers only when
  /// leaving an active turn rather than during initial `starting -> idle` load.
  ProcessStatus? _lastStatus;

  ChatStateUpdate handle(
    ServerMessage msg, {
    required bool isBackground,
    bool isCodex = false,
    Set<String> ignoredToolUseIds = const {},
  }) {
    if (msg is HistoryMessage) {
      pendingInputs.restore(msg.messages, ignoredIds: ignoredToolUseIds);
    } else if (msg is! PastHistoryMessage) {
      pendingInputs.apply(msg, ignoredIds: ignoredToolUseIds);
    }
    switch (msg) {
      case StatusMessage(:final status):
        return _handleStatus(status, isBackground: isBackground);
      case ThinkingDeltaMessage(:final text):
        currentThinkingText += text;
        return const ChatStateUpdate();
      case StreamDeltaMessage(:final text):
        return _handleStreamDelta(text);
      case AssistantServerMessage(:final message):
        return _handleAssistant(
          msg,
          message,
          isBackground: isBackground,
          isCodex: isCodex,
        );
      case ContextCompactionMessage():
        return ChatStateUpdate(entriesToAdd: [ServerChatEntry(msg)]);
      case SessionRecapMessage(:final content):
        if (content.trim().isEmpty) return const ChatStateUpdate();
        return ChatStateUpdate(entriesToAdd: [ServerChatEntry(msg)]);
      case AgentActivityMessage():
        // Handled directly by StreamingStateCubit to avoid full state rebuilds.
        return const ChatStateUpdate();
      case SessionTranscriptMessage():
        // Consumed by the transcript screen; not part of the chat.
        return const ChatStateUpdate();
      case PastHistoryMessage(:final claudeSessionId, :final messages):
        return _handlePastHistory(messages, claudeSessionId: claudeSessionId);
      case HistoryMessage(:final messages):
        return _handleHistory(messages, ignoredToolUseIds: ignoredToolUseIds);
      case ConversationQueueMessage(:final items):
        return ChatStateUpdate(
          queuedInput: items.isNotEmpty ? items.first : null,
          clearQueuedInput: items.isEmpty,
        );
      case BackgroundTasksMessage(:final tasks):
        return ChatStateUpdate(backgroundTasks: tasks);
      case SystemMessage(
        :final subtype,
        :final slashCommands,
        :final skills,
        :final skillMetadata,
        :final apps,
        :final appMetadata,
        :final plugins,
        :final pluginMetadata,
      ):
        return _handleSystem(
          msg,
          subtype,
          slashCommands,
          skills,
          skillMetadata,
          apps,
          appMetadata,
          plugins: plugins,
          pluginMetadata: pluginMetadata,
          isCodex: isCodex,
        );
      case PermissionRequestMessage(
        :final toolUseId,
        :final toolName,
        :final input,
      ):
        logger.info(
          '[handler] permission_request: '
          'tool=$toolName id=$toolUseId',
        );
        if (msg.usesAskUserUi) {
          return ChatStateUpdate(
            entriesToAdd: [ServerChatEntry(msg)],
            askToolUseId: toolUseId,
            askInput: input,
          );
        }
        return ChatStateUpdate(
          entriesToAdd: [ServerChatEntry(msg)],
          pendingToolUseId: toolUseId,
          pendingPermission: msg,
          inPlanMode: toolName == 'ExitPlanMode' ? true : null,
        );
      case PermissionResolvedMessage(:final toolUseId):
        logger.info('[handler] permission_resolved: id=$toolUseId');
        return ChatStateUpdate(entriesToAdd: [ServerChatEntry(msg)]);
      case ResultMessage(:final subtype, :final cost):
        return _handleResult(
          msg,
          subtype,
          cost,
          isBackground: isBackground,
          isCodex: isCodex,
        );
      case ToolUseSummaryMessage(:final precedingToolUseIds):
        return ChatStateUpdate(
          entriesToAdd: [ServerChatEntry(msg)],
          toolUseIdsToHide: precedingToolUseIds.toSet(),
        );
      case UserInputMessage(
        :final text,
        :final clientMessageId,
        :final userMessageUuid,
        :final isSynthetic,
        :final isMeta,
        :final imageCount,
        :final imageUrls,
        :final timestamp,
      ):
        // Skip synthetic and meta messages (e.g. plan approval, Task agent
        // prompts, skill loading prompts).
        if (isSynthetic || isMeta) return const ChatStateUpdate();
        if (userMessageUuid != null) {
          // SDK echoed user message with UUID — update existing entry's UUID
          // so it becomes rewindable, instead of adding a duplicate.
          return ChatStateUpdate(
            userUuidUpdate: (
              text: text,
              uuid: userMessageUuid,
              clientMessageId: clientMessageId,
              imageCount: imageCount,
              imageUrls: imageUrls,
              timestamp: timestamp,
            ),
          );
        }
        // No UUID — add as new entry (fallback)
        return ChatStateUpdate(
          entriesToAdd: [
            UserChatEntry(
              text,
              clientMessageId: clientMessageId,
              status: MessageStatus.sent,
            ),
          ],
        );
      case InputAckMessage(:final queued, :final clientMessageId):
        return ChatStateUpdate(
          markUserMessagesSent: true,
          markUserMessagesQueued: queued,
          userStatusClientMessageId: clientMessageId,
        );
      case InputRejectedMessage(:final clientMessageId):
        logger.warning('[handler] input_rejected');
        return ChatStateUpdate(
          markUserMessagesFailed: true,
          userStatusClientMessageId: clientMessageId,
        );
      case RenameResultMessage(:final success, :final error):
        if (!success) {
          logger.warning(
            '[handler] rename failed: ${error ?? "unknown reason"}',
          );
        }
        return const ChatStateUpdate();
      case PushRegistrationResultMessage():
        // Consumed globally by SettingsCubit. Never retain the FCM token in a
        // per-session chat transcript.
        return const ChatStateUpdate();
      case ErrorMessage(:final message, :final errorCode):
        // Directory probes and listing failures belong to the file browser.
        if (msg.requestId?.startsWith('browser-directory-') ?? false) {
          return const ChatStateUpdate();
        }
        // Transcript failures are shown by the transcript screen.
        if (isSessionTranscriptRequestId(msg.requestId)) {
          return const ChatStateUpdate();
        }
        if (errorCode == 'goal_get_failed') {
          logger.warning('[handler] goal lookup unavailable: $message');
          return const ChatStateUpdate();
        }
        // Suppress duplicate git errors when the tip was already shown
        if (errorCode == 'git_not_available' && _gitTipShown) {
          return const ChatStateUpdate();
        }
        // New Bridge (≥ 1.23.0): includes errorCode + original message type
        if (errorCode == 'unsupported_message') {
          return _handleUnsupportedMessage(message);
        }
        // Old Bridge (< 1.23.0): no errorCode, string match fallback.
        // Type is unknown so always suppress.
        if (message == 'Invalid message format') {
          logger.warning(
            '[handler] old bridge: unsupported message (type unknown)',
          );
          return const ChatStateUpdate();
        }
        logger.error('[handler] error message: $message');
        return ChatStateUpdate(entriesToAdd: [ServerChatEntry(msg)]);
      default:
        return ChatStateUpdate(entriesToAdd: [ServerChatEntry(msg)]);
    }
  }

  /// Decide whether to suppress or show a hint for a message type the Bridge
  /// does not support.
  ChatStateUpdate _handleUnsupportedMessage(String messageType) {
    final action =
        _unsupportedActions[messageType] ?? UnsupportedAction.suppress;
    switch (action) {
      case UnsupportedAction.suppress:
        logger.info('[handler] suppressed unsupported: $messageType');
        return const ChatStateUpdate();
      case UnsupportedAction.showUpdateHint:
        logger.warning('[handler] unsupported (needs update): $messageType');
        return ChatStateUpdate(
          entriesToAdd: [
            ServerChatEntry(
              ErrorMessage(
                message:
                    'This feature requires a newer Bridge server.\n'
                    'Run: npm install -g sozoro-bridge@latest (installed as @ccpocket/bridge? npm install -g @ccpocket/bridge@latest)',
                errorCode: 'bridge_update_required',
              ),
            ),
          ],
        );
    }
  }

  ChatStateUpdate _handleStatus(
    ProcessStatus status, {
    required bool isBackground,
  }) {
    final previousStatus = _lastStatus;
    _lastStatus = status;
    final wasActiveTurn =
        previousStatus == ProcessStatus.running ||
        previousStatus == ProcessStatus.compacting ||
        previousStatus == ProcessStatus.waitingApproval;
    final hasBufferedStream =
        currentStreaming != null || currentThinkingText.isNotEmpty;
    final effects = <ChatSideEffect>{};
    final bool resetPending;
    final bool resetStreaming;
    if (status == ProcessStatus.waitingApproval) {
      effects.add(ChatSideEffect.heavyHaptic);
      if (isBackground) effects.add(ChatSideEffect.notifyApprovalRequired);
      resetPending = false;
      resetStreaming = false;
    } else if (status == ProcessStatus.idle ||
        status == ProcessStatus.starting) {
      // Only reset pending on terminal states, not on transient 'running'
      // status. This prevents a race condition where
      // PermissionRequestMessage arrives before StatusMessage(waitingApproval)
      // and an intervening StatusMessage(running) would clear the pending state.
      resetPending = true;
      resetStreaming = wasActiveTurn || hasBufferedStream;
      if (resetStreaming) {
        currentStreaming = null;
        currentThinkingText = '';
      }
    } else {
      resetPending = false;
      resetStreaming = false;
    }
    return ChatStateUpdate(
      status: status,
      resetPending: resetPending,
      resetStreaming: resetStreaming,
      sideEffects: effects,
    );
  }

  ChatStateUpdate _handleStreamDelta(String text) {
    if (currentStreaming == null) {
      currentStreaming = StreamingChatEntry(text: text);
      return ChatStateUpdate(entriesToAdd: [currentStreaming!]);
    }
    currentStreaming!.text += text;
    return const ChatStateUpdate();
  }

  ChatStateUpdate _handleAssistant(
    AssistantServerMessage msg,
    AssistantMessage message, {
    required bool isBackground,
    required bool isCodex,
  }) {
    final effects = <ChatSideEffect>{ChatSideEffect.collapseToolResults};

    // Blank thinking blocks carry no UI value and must not suppress a real
    // accumulated thinking stream.
    final filteredContent = message.content
        .where(
          (content) =>
              content is! ThinkingContent || content.thinking.trim().isNotEmpty,
        )
        .toList(growable: false);
    var displayMessage = filteredContent.length == message.content.length
        ? message
        : AssistantMessage(
            id: message.id,
            role: message.role,
            content: filteredContent,
            model: message.model,
          );

    // Inject accumulated thinking text.
    final accumulatedThinking = currentThinkingText.trim();
    if (accumulatedThinking.isNotEmpty) {
      final hasThinking = displayMessage.content.any(
        (content) => content is ThinkingContent,
      );
      // Claude narration streams as thinking deltas, but the Bridge delivers
      // the final block as text; don't show it twice.
      final streamedNarration = displayMessage.content.any(
        (content) =>
            content is TextContent &&
            content.text.trim() == accumulatedThinking,
      );
      if (!hasThinking && !streamedNarration) {
        displayMessage = AssistantMessage(
          id: displayMessage.id,
          role: displayMessage.role,
          content: [
            ThinkingContent(thinking: currentThinkingText),
            ...displayMessage.content,
          ],
          model: displayMessage.model,
        );
      }
    }
    final displayMsg = identical(displayMessage, message)
        ? msg
        : AssistantServerMessage(
            message: displayMessage,
            messageUuid: msg.messageUuid,
            images: msg.images,
          );
    currentThinkingText = '';

    // Build entry — replace streaming if present
    final entry = ServerChatEntry(displayMsg);
    final replaceStreaming = currentStreaming;
    currentStreaming = null;

    // Extract tool use info
    String? askToolUseId;
    Map<String, dynamic>? askInput;
    String? pendingToolUseId;
    PermissionRequestMessage? pendingPermission;
    bool? inPlanMode;
    for (final content in message.content) {
      if (content is ToolUseContent) {
        if (content.name == 'AskUserQuestion' &&
            hasRequestUserInputQuestions(content.input)) {
          askToolUseId = content.id;
          askInput = content.input;
          effects.add(ChatSideEffect.mediumHaptic);
          if (isBackground) effects.add(ChatSideEffect.notifyAskQuestion);
        } else {
          pendingToolUseId = content.id;
          pendingPermission = content.name == 'AskUserQuestion'
              ? PermissionRequestMessage(
                  toolUseId: content.id,
                  toolName: content.name,
                  input: content.input,
                )
              : null;
          if (content.name == 'EnterPlanMode') {
            inPlanMode = true;
          }
        }
      }
    }
    if (isCodex && inPlanMode == null && _isCodexPlanUpdateMessage(message)) {
      inPlanMode = true;
    }

    final isSwarmPostOnly =
        message.content.isNotEmpty &&
        message.content.every(
          (content) =>
              content is ToolUseContent && content.name == swarmPostToolName,
        );

    return ChatStateUpdate(
      entriesToAdd: [entry],
      resetStreaming:
          replaceStreaming != null || accumulatedThinking.isNotEmpty,
      markUserMessagesSent: !isSwarmPostOnly,
      askToolUseId: askToolUseId,
      askInput: askInput,
      pendingToolUseId: pendingToolUseId,
      pendingPermission: pendingPermission,
      inPlanMode: inPlanMode,
      sideEffects: effects,
    );
  }

  ChatStateUpdate _handlePastHistory(
    List<PastMessage> messages, {
    String? claudeSessionId,
  }) {
    final entries = <ChatEntry>[];
    for (final m in messages) {
      final ts = m.timestamp != null
          ? DateTime.tryParse(m.timestamp!)?.toLocal()
          : null;
      if (m.compaction case final compaction?) {
        entries.add(ServerChatEntry(compaction, timestamp: ts));
      } else if (m.recap case final recap? when recap.content.isNotEmpty) {
        entries.add(ServerChatEntry(recap, timestamp: ts));
      } else if (m.role == 'tool_result') {
        entries.add(
          ServerChatEntry(
            ToolResultMessage(
              toolUseId: m.toolUseId ?? 'past-tool-result-${entries.length}',
              content:
                  m.toolResultContent ??
                  m.content
                      .whereType<TextContent>()
                      .map((c) => c.text)
                      .join('\n'),
              toolName: m.toolName,
              images: m.images,
            ),
            timestamp: ts,
          ),
        );
      } else if (m.role == 'user') {
        // Skip meta messages (e.g. skill loading prompts)
        if (m.isMeta) continue;
        final texts = m.content
            .whereType<TextContent>()
            .map((c) => c.text)
            .toList();
        final imageUrls = m.images.map((image) => image.url).toList();
        final imageCount = m.imageCount > 0 ? m.imageCount : imageUrls.length;
        if (texts.isNotEmpty || imageCount > 0) {
          final joined = texts.join('\n');
          entries.add(
            UserChatEntry(
              joined,
              timestamp: ts,
              status: MessageStatus.sent,
              messageUuid: m.uuid,
              imageCount: imageCount,
              imageUrls: imageUrls,
            ),
          );
        }
      } else if (m.role == 'assistant') {
        entries.add(
          ServerChatEntry(
            AssistantServerMessage(
              message: AssistantMessage(
                id: '',
                role: 'assistant',
                content: m.content,
                model: '',
              ),
              messageUuid: m.uuid,
              images: m.images,
            ),
            timestamp: ts,
          ),
        );
      }
    }
    return ChatStateUpdate(
      entriesToPrepend: entries,
      claudeSessionId: claudeSessionId,
    );
  }

  ChatStateUpdate _handleHistory(
    List<ServerMessage> messages, {
    Set<String> ignoredToolUseIds = const {},
  }) {
    final entries = <ChatEntry>[];
    ProcessStatus? lastStatus;
    List<SlashCommand>? commands;
    var isCodexSession = false;

    // Restore the first unanswered user action in arrival order.
    String? claudeSessionId;
    String? projectPath;
    String? codexModel;
    ReasoningEffort? codexModelReasoningEffort;
    CodexSpeed? codexSpeed;
    String? claudeModel;
    ClaudeEffort? claudeEffort;
    bool? claudeFastMode;
    bool? claudeUltracode;
    var sawClaudeSettings = false;
    AntigravitySettings? antigravitySettings;
    QueuedInputItem? queuedInput;
    var clearQueuedInput = false;

    // Track last known timestamp from user messages so server entries
    // (which don't carry timestamps) inherit a realistic time instead of
    // DateTime.now(). Without this, the time gap between a user entry
    // (original timestamp) and a server entry (DateTime.now()) triggers
    // spurious timestamp labels in the chat UI.
    DateTime? lastKnownTs;

    for (final m in messages) {
      if (m is StatusMessage) {
        lastStatus = m.status;
      } else if (m is ConversationQueueMessage) {
        queuedInput = m.items.isNotEmpty ? m.items.first : null;
        clearQueuedInput = m.items.isEmpty;
      } else if (m is InputAckMessage ||
          m is InputRejectedMessage ||
          m is AgentActivityMessage) {
        // Runtime cache may contain transient acknowledgements. They should
        // not become visible history entries during cache restoration.
        continue;
      } else if (m is UserInputMessage) {
        // Skip synthetic and meta messages
        if (m.isSynthetic || m.isMeta) continue;
        // Convert user_input to UserChatEntry with UUID and timestamp
        final ts = m.timestamp != null
            ? DateTime.tryParse(m.timestamp!)?.toLocal()
            : null;
        if (ts != null) lastKnownTs = ts;
        entries.add(
          UserChatEntry(
            m.text,
            status: MessageStatus.sent,
            clientMessageId: m.clientMessageId,
            messageUuid: m.userMessageUuid,
            imageCount: m.imageCount,
            imageUrls: m.imageUrls,
            timestamp: ts,
          ),
        );
      } else {
        // Don't add internal metadata messages as visible entries.
        // codex_settings is re-sent after every history sync.
        if (m is! SystemMessage ||
            (m.subtype == 'init' && m.provider == Provider.codex.value) ||
            (m.subtype != 'init' &&
                m.subtype != 'supported_commands' &&
                m.subtype != 'session_created' &&
                m.subtype != 'set_codex_model' &&
                m.subtype != 'set_codex_speed' &&
                m.subtype != 'codex_settings' &&
                m.subtype != 'claude_settings' &&
                m.subtype != 'antigravity_settings')) {
          entries.add(ServerChatEntry(m, timestamp: lastKnownTs));
        }
        // Restore slash commands from history (init, supported_commands, or
        // session_created with cached commands)
        if (m is SystemMessage &&
            (m.subtype == 'init' ||
                m.subtype == 'supported_commands' ||
                m.subtype == 'session_created')) {
          if (m.provider == Provider.codex.value) {
            isCodexSession = true;
          }
          final isCompletionSnapshot = m.subtype == 'supported_commands';
          final hasCompletionEntities =
              m.slashCommands.isNotEmpty ||
              m.skills.isNotEmpty ||
              m.apps.isNotEmpty ||
              m.plugins.isNotEmpty;
          if (isCompletionSnapshot || hasCompletionEntities) {
            commands = _buildCommandList(
              m.slashCommands,
              m.skills,
              m.skillMetadata,
              m.apps,
              m.appMetadata,
              plugins: m.plugins,
              pluginMetadata: m.pluginMetadata,
              descriptions: m.slashCommandDescriptions,
              includeDollarEntities: isCodexSession,
            );
          }
          // Extract claudeSessionId for image loading etc.
          // Prefer full Claude CLI UUID over Bridge's 8-char ID.
          if (m.claudeSessionId != null) {
            claudeSessionId = m.claudeSessionId;
          } else if (m.sessionId != null) {
            claudeSessionId = m.sessionId;
          }
        }
        if (m is SystemMessage && m.projectPath?.trim().isNotEmpty == true) {
          projectPath = m.projectPath;
        }
        if (m is SystemMessage && m.antigravity != null) {
          // The whole object is sent each time; the latest one wins.
          antigravitySettings = m.antigravity;
        }
        if (m is SystemMessage && m.subtype == 'claude_settings') {
          sawClaudeSettings = true;
          claudeModel = m.model?.trim().isNotEmpty == true ? m.model : null;
          claudeEffort = claudeEffortByValue(m.effort);
          claudeFastMode = m.fastMode;
          claudeUltracode = m.ultracode;
        } else if (m is SystemMessage &&
            m.provider != Provider.antigravity.value) {
          if (m.model?.trim().isNotEmpty == true) {
            codexModel = m.model;
          }
          final effort = reasoningEffortByValue(m.modelReasoningEffort);
          if (effort != null) codexModelReasoningEffort = effort;
          if (m.serviceTier != null) {
            codexSpeed = codexSpeedFromRaw(m.serviceTier);
          }
        }
      }
    }

    final firstAction = pendingInputs.first;

    final previousStatus = _lastStatus;
    if (lastStatus != null) {
      _lastStatus = lastStatus;
    }
    final wasActiveTurn =
        previousStatus == ProcessStatus.running ||
        previousStatus == ProcessStatus.compacting ||
        previousStatus == ProcessStatus.waitingApproval;
    final hasBufferedStream =
        currentStreaming != null || currentThinkingText.isNotEmpty;
    final resetStreaming =
        (lastStatus == ProcessStatus.idle ||
            lastStatus == ProcessStatus.starting) &&
        (wasActiveTurn || hasBufferedStream);
    if (resetStreaming) {
      currentStreaming = null;
      currentThinkingText = '';
    }

    final restoreQuestion = firstAction != null && firstAction.usesAskUserUi;
    final restorePermission = firstAction != null && !firstAction.usesAskUserUi;
    return ChatStateUpdate(
      status: lastStatus,
      entriesToAdd: entries,
      replaceEntries: true,
      resetStreaming: resetStreaming,
      slashCommands: commands,
      pendingToolUseId: restorePermission ? firstAction.toolUseId : null,
      pendingPermission: restorePermission ? firstAction : null,
      askToolUseId: restoreQuestion ? firstAction.toolUseId : null,
      askInput: restoreQuestion ? firstAction.input : null,
      claudeSessionId: claudeSessionId,
      projectPath: projectPath,
      codexModel: codexModel,
      codexModelReasoningEffort: codexModelReasoningEffort,
      codexSpeed: codexSpeed,
      claudeModel: claudeModel,
      claudeEffort: claudeEffort,
      claudeFastMode: claudeFastMode,
      claudeUltracode: claudeUltracode,
      replaceClaudeSettings: sawClaudeSettings,
      antigravitySettings: antigravitySettings,
      queuedInput: queuedInput,
      clearQueuedInput: clearQueuedInput,
    );
  }

  ChatStateUpdate _handleSystem(
    ServerMessage msg,
    String subtype,
    List<String> slashCommands,
    List<String> skills,
    List<CodexSkillMetadata> skillMetadata,
    List<String> apps,
    List<CodexAppMetadata> appMetadata, {
    List<String> plugins = const [],
    List<CodexPluginMetadata> pluginMetadata = const [],
    required bool isCodex,
  }) {
    List<SlashCommand>? commands;
    PermissionMode? permissionMode;
    ExecutionMode? executionMode;
    CodexApprovalPolicy? codexApprovalPolicy;
    String? codexApprovalsReviewer;
    CodexPermissionsMode? codexPermissionsMode;
    bool? inPlanMode;
    bool? planMode;
    String? codexModel;
    ReasoningEffort? codexModelReasoningEffort;
    CodexSpeed? codexSpeed;
    bool hasExecutionSignals(SystemMessage message) =>
        message.executionMode != null ||
        message.permissionMode != null ||
        message.approvalPolicy != null;
    bool hasPlanSignals(SystemMessage message) =>
        message.planMode != null || message.permissionMode != null;
    final isCompletionSnapshot = subtype == 'supported_commands';
    if ((subtype == 'init' ||
            subtype == 'session_created' ||
            isCompletionSnapshot) &&
        (isCompletionSnapshot ||
            slashCommands.isNotEmpty ||
            skills.isNotEmpty ||
            apps.isNotEmpty ||
            plugins.isNotEmpty)) {
      commands = _buildCommandList(
        slashCommands,
        skills,
        skillMetadata,
        apps,
        appMetadata,
        plugins: plugins,
        pluginMetadata: pluginMetadata,
        descriptions: msg is SystemMessage
            ? msg.slashCommandDescriptions
            : const {},
        includeDollarEntities: isCodex,
      );
    }
    if (msg is SystemMessage && msg.permissionMode != null) {
      codexApprovalsReviewer = msg.approvalsReviewer;
      codexPermissionsMode = codexPermissionsModeFromRaw(
        msg.codexPermissionsMode,
      );
      permissionMode = PermissionMode.values.cast<PermissionMode?>().firstWhere(
        (mode) => mode?.value == msg.permissionMode,
        orElse: () => null,
      );
      if (hasExecutionSignals(msg)) {
        executionMode = deriveExecutionMode(
          provider: msg.provider,
          executionMode: msg.executionMode,
          permissionMode: msg.permissionMode,
          approvalPolicy: msg.approvalPolicy,
        );
        codexApprovalPolicy =
            codexApprovalPolicyFromRaw(
              resolveCodexApprovalPolicy(
                approvalPolicy: msg.approvalPolicy,
                executionMode: msg.executionMode,
              ),
            ) ??
            codexApprovalPolicyFromLegacyExecutionMode(msg.executionMode);
      }
      if (hasPlanSignals(msg)) {
        planMode = derivePlanMode(
          planMode: msg.planMode,
          permissionMode: msg.permissionMode,
        );
      }
      if (subtype == 'set_permission_mode' && permissionMode != null) {
        inPlanMode = planMode;
      }
    } else if (msg is SystemMessage) {
      codexApprovalsReviewer = msg.approvalsReviewer;
      codexPermissionsMode = codexPermissionsModeFromRaw(
        msg.codexPermissionsMode,
      );
      if (hasExecutionSignals(msg)) {
        executionMode = deriveExecutionMode(
          provider: msg.provider,
          executionMode: msg.executionMode,
          permissionMode: msg.permissionMode,
          approvalPolicy: msg.approvalPolicy,
        );
        if (isCodex || msg.provider == Provider.codex.value) {
          codexApprovalPolicy =
              codexApprovalPolicyFromRaw(
                resolveCodexApprovalPolicy(
                  approvalPolicy: msg.approvalPolicy,
                  executionMode: msg.executionMode,
                ),
              ) ??
              codexApprovalPolicyFromLegacyExecutionMode(msg.executionMode);
        }
      }
      if (hasPlanSignals(msg)) {
        planMode = derivePlanMode(
          planMode: msg.planMode,
          permissionMode: msg.permissionMode,
        );
      }
      if (subtype == 'set_permission_mode') {
        inPlanMode = planMode;
      }
    }
    String? claudeModel;
    ClaudeEffort? claudeEffort;
    bool? claudeFastMode;
    bool? claudeUltracode;
    if (msg is SystemMessage && subtype == 'claude_settings') {
      claudeModel = msg.model?.trim().isNotEmpty == true ? msg.model : null;
      claudeEffort = claudeEffortByValue(msg.effort);
      claudeFastMode = msg.fastMode;
      claudeUltracode = msg.ultracode;
    }
    if (msg is SystemMessage && msg.provider == Provider.codex.value) {
      codexModel = sanitizeCodexModelName(msg.model);
      codexModelReasoningEffort = reasoningEffortByValue(
        msg.modelReasoningEffort,
      );
      if (msg.serviceTier != null) {
        codexSpeed = codexSpeedFromRaw(msg.serviceTier);
      }
    }
    // Extract claudeSessionId from session_created or init messages.
    // Prefer the full Claude CLI UUID (claudeSessionId) over the Bridge's
    // internal 8-char ID (sessionId) for JSONL file lookups.
    // claude_settings and antigravity_settings carry the Bridge session id,
    // not the provider id.
    final sessionId =
        msg is SystemMessage &&
            subtype != 'claude_settings' &&
            subtype != 'antigravity_settings'
        ? (msg.claudeSessionId ?? msg.sessionId)
        : null;
    // Track git tip to suppress duplicate git errors later
    if (subtype == 'tip' &&
        msg is SystemMessage &&
        msg.tipCode == 'git_not_available') {
      _gitTipShown = true;
    }
    // Claude init is metadata only. Codex init and tips remain visible.
    final addEntry =
        subtype == 'tip' ||
        (subtype == 'init' &&
            msg is SystemMessage &&
            msg.provider == Provider.codex.value);
    return ChatStateUpdate(
      entriesToAdd: addEntry ? [ServerChatEntry(msg)] : [],
      permissionMode: permissionMode,
      executionMode: executionMode,
      codexApprovalPolicy: codexApprovalPolicy,
      codexApprovalsReviewer: codexApprovalsReviewer,
      codexPermissionsMode: codexPermissionsMode,
      codexModel: codexModel,
      codexModelReasoningEffort: codexModelReasoningEffort,
      codexSpeed: codexSpeed,
      claudeModel: claudeModel,
      claudeEffort: claudeEffort,
      claudeFastMode: claudeFastMode,
      claudeUltracode: claudeUltracode,
      replaceClaudeSettings: subtype == 'claude_settings',
      antigravitySettings: msg is SystemMessage ? msg.antigravity : null,
      planMode: planMode,
      inPlanMode: inPlanMode,
      slashCommands: commands,
      claudeSessionId: sessionId,
      projectPath: msg is SystemMessage ? msg.projectPath : null,
    );
  }

  ChatStateUpdate _handleResult(
    ServerMessage msg,
    String subtype,
    double? cost, {
    required bool isBackground,
    required bool isCodex,
  }) {
    logger.info('[handler] result: subtype=$subtype cost=$cost');
    final effects = <ChatSideEffect>{ChatSideEffect.lightHaptic};
    final isStopped = subtype == 'stopped';
    if (isBackground && !isStopped) {
      final notification = msg is ResultMessage ? msg.notification : null;
      if (notification == null) {
        effects.add(ChatSideEffect.notifySessionComplete);
      } else {
        final effect = goalNotificationEffect(notification);
        if (effect != null) effects.add(effect);
      }
    }
    currentStreaming = null;
    currentThinkingText = '';
    if (isStopped) {
      effects.add(ChatSideEffect.clearPlanFeedback);
    }
    return ChatStateUpdate(
      entriesToAdd: [ServerChatEntry(msg)],
      status: isStopped ? ProcessStatus.idle : null,
      costDelta: cost,
      resetPending: isStopped,
      resetAsk: isStopped,
      resetStreaming: true,
      inPlanMode: isStopped
          ? false
          : (isCodex && subtype == 'success')
          ? false
          : null,
      markUserMessagesSent: true,
      sideEffects: effects,
    );
  }

  bool _isCodexPlanUpdateMessage(AssistantMessage message) {
    for (final content in message.content) {
      switch (content) {
        case ToolUseContent(:final name) when isCodexUpdatePlanTool(name):
          return true;
        case TextContent(:final text):
          if (text.trimLeft().startsWith('Plan update:')) return true;
        case _:
          break;
      }
    }
    return false;
  }

  /// Build slash command list from server-provided names.
  ///
  /// Only includes commands reported by the CLI via `system.init`.
  /// Commands not in this list (e.g. /clear, /help, /plan) are CLI-interactive
  /// only and return "Unknown skill" when sent through the SDK.
  static List<SlashCommand> _buildCommandList(
    List<String> commands,
    List<String> skills,
    List<CodexSkillMetadata> skillMetadata,
    List<String> apps,
    List<CodexAppMetadata> appMetadata, {
    List<String> plugins = const [],
    List<CodexPluginMetadata> pluginMetadata = const [],
    Map<String, String> descriptions = const {},
    required bool includeDollarEntities,
  }) {
    final skillSet = skills.toSet();
    final appSet = apps.toSet();
    final knownNames = knownCommands.keys.toSet();
    // Build a lookup map from skill name to full metadata
    final metaMap = <String, CodexSkillMetadata>{};
    for (final meta in skillMetadata) {
      metaMap[meta.name] = meta;
    }
    final appMetaMap = <String, CodexAppMetadata>{};
    for (final meta in appMetadata) {
      appMetaMap[meta.id] = meta;
    }
    final pluginSet = plugins.toSet();
    final pluginMetaMap = <String, CodexPluginMetadata>{};
    for (final meta in pluginMetadata) {
      pluginMetaMap[meta.name] = meta;
    }
    final result = commands.map((name) {
      final category = skillSet.contains(name)
          ? SlashCommandCategory.skill
          : knownNames.contains(name)
          ? SlashCommandCategory.builtin
          : SlashCommandCategory.project;
      final meta = metaMap[name];
      return buildSlashCommand(
        name,
        category: category,
        skillMeta: meta,
        description: descriptions[name],
      );
    }).toList();
    final slashCommands = result.map((item) => item.command).toSet();
    if (includeDollarEntities) {
      for (final name in skills) {
        final meta = metaMap[name];
        if (meta != null && slashCommands.add('/$name')) {
          result.add(buildSlashSkill(meta));
        }
      }
    }
    if (includeDollarEntities) {
      for (final name in skills) {
        final meta = metaMap[name];
        if (meta != null) {
          result.add(buildDollarSkill(meta));
        }
      }
      for (final id in apps) {
        final meta = appMetaMap[id];
        if (meta != null && appSet.contains(id)) {
          result.add(buildDollarApp(meta));
        }
      }
      for (final name in plugins) {
        final meta = pluginMetaMap[name];
        if (meta != null && pluginSet.contains(name)) {
          result.add(buildAtPlugin(meta));
        }
      }
    }
    return result;
  }
}
