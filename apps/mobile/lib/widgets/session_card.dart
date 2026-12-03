import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/messages.dart';
import '../theme/app_theme.dart';
import '../theme/provider_style.dart';
import '../utils/command_parser.dart';
import 'adaptive_context_menu.dart';
import 'codex_environment_summary.dart';
import 'plan_detail_sheet.dart';
import 'pin_toggle_button.dart';
import 'session_visual_status.dart';
import 'session_card/status_dot.dart';
import 'session_card/header_widgets.dart';
import 'session_card/approval_areas.dart';
import 'session_card/ask_user_area.dart';
import 'session_card/settings_summary.dart';
export 'session_card/recent_session_card.dart';

/// Card for a currently running session
class RunningSessionCard extends StatefulWidget {
  final SessionInfo session;
  final String? projectNameOverride;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final ValueChanged<Offset?>? onShowActions;
  final void Function(String toolUseId, {bool clearContext})? onApprove;
  final ValueChanged<String>? onApproveAlways;
  final void Function(String toolUseId, {String? message})? onReject;
  final void Function(String toolUseId, String result)? onAnswer;
  final VoidCallback? onStop;
  final bool isUnseen;
  final bool isSelected;
  final bool isPinned;
  final VoidCallback? onTogglePinned;

  const RunningSessionCard({
    super.key,
    required this.session,
    this.projectNameOverride,
    required this.onTap,
    this.onLongPress,
    this.onShowActions,
    this.onApprove,
    this.onApproveAlways,
    this.onReject,
    this.onAnswer,
    this.onStop,
    this.isUnseen = false,
    this.isSelected = false,
    this.isPinned = false,
    this.onTogglePinned,
  });

  @override
  State<RunningSessionCard> createState() => _RunningSessionCardState();
}

class _RunningSessionCardState extends State<RunningSessionCard> {
  late final TextEditingController _planFeedbackController;
  String? _activePlanToolUseId;

  @override
  void initState() {
    super.initState();
    _planFeedbackController = TextEditingController();
  }

  @override
  void dispose() {
    _planFeedbackController.dispose();
    super.dispose();
  }

  void _syncPlanApprovalState(PermissionRequestMessage? permission) {
    final toolUseId = permission?.toolUseId;
    if (_activePlanToolUseId == toolUseId) return;
    _activePlanToolUseId = toolUseId;
    _planFeedbackController.clear();
  }

  String? _extractPlanText(PermissionRequestMessage permission) {
    final raw = permission.input['plan'];
    if (raw is String && raw.trim().isNotEmpty) {
      return raw;
    }
    return null;
  }

  Future<void> _openPlanSheet(PermissionRequestMessage permission) async {
    final originalText = _extractPlanText(permission);
    if (originalText == null || !mounted) return;
    await showPlanDetailSheet(context, originalText);
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final appColors = Theme.of(context).extension<AppColors>()!;
    final isCodexSession = session.provider == Provider.codex.value;
    final visualStatus = sessionVisualStatusFor(
      rawStatus: session.status,
      permissionMode: session.effectivePermissionMode,
      planMode: session.resolvedPlanMode,
      pendingPermission: session.pendingPermission,
    );
    final statusDetail = visualStatus.detail;
    // The status follows the main turn only; work left running after it
    // (agents, shells, monitors, Codex terminals) gets its own counts, drawn
    // in the running color so a Ready session still shows live work.
    final subagentBadgeCount = isCodexSession
        ? 0
        : session.backgroundAgentCount;
    final backgroundBadgeCount = isCodexSession
        ? session.backgroundTaskCount
        : session.backgroundTaskCount - session.backgroundAgentCount;
    final backgroundWorkColor = appColors.statusRunning;
    final isReadyUnseen =
        visualStatus.primary == SessionPrimaryStatus.ready && widget.isUnseen;
    final statusColor = switch (visualStatus.primary) {
      SessionPrimaryStatus.working => appColors.statusRunning,
      SessionPrimaryStatus.needsYou => appColors.statusApproval,
      SessionPrimaryStatus.ready =>
        isReadyUnseen
            ? Theme.of(context).colorScheme.onSurface
            : appColors.statusIdle,
    };

    final permission = session.pendingPermission;
    final hasPermission = permission != null;
    final queuedInput = session.queuedInput;
    final isPlanApproval =
        hasPermission && permission.toolName == 'ExitPlanMode';
    final isToolSuggestion = hasPermission && permission.isToolSuggestion;
    final hasQuestionPrompt = hasPermission && permission.usesAskUserUi;
    if (isPlanApproval) {
      _syncPlanApprovalState(permission);
    } else {
      _syncPlanApprovalState(null);
    }
    final projectName = widget.projectNameOverride ?? session.projectName;
    final provider = providerFromRaw(session.provider);
    final providerStyle = providerStyleFor(context, provider);
    final elapsed = _formatElapsed(session.lastActivityAt);
    final agentLabel = formatSessionAgentLabel(
      session.agentNickname,
      session.agentRole,
    );
    final sessionName = session.name?.trim();
    final hasName = sessionName != null && sessionName.isNotEmpty;
    final displayMessage = formatCommandText(
      session.lastMessage.replaceAll(RegExp(r'\s+'), ' ').trim(),
    );
    final isDuplicateMessage =
        hasName && isDuplicateSessionPreview(sessionName, displayMessage);
    final showInlineMessageInHeader = !hasName && displayMessage.isNotEmpty;
    final showSecondaryMessage =
        hasName && displayMessage.isNotEmpty && !isDuplicateMessage;
    final colorScheme = Theme.of(context).colorScheme;
    final card = Card(
      margin: const EdgeInsets.symmetric(vertical: 3, horizontal: 0),
      elevation: 0,
      color: colorScheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: widget.isSelected
              ? statusColor.withValues(alpha: 0.95)
              : colorScheme.outlineVariant.withValues(alpha: 0.45),
          width: widget.isSelected ? 2.2 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
        onLongPress: widget.onShowActions == null ? widget.onLongPress : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _RunningSessionCardHeader(
              sessionId: session.id,
              sessionName: hasName ? sessionName : null,
              inlineMessage: showInlineMessageInHeader ? displayMessage : null,
              visualStatus: visualStatus,
              statusDetail: statusDetail,
              statusColor: statusColor,
              isReadyUnseen: isReadyUnseen,
              inboxCount: session.sessionInbox?.items.length,
              queuedInput: queuedInput,
              isPinned: widget.isPinned,
              onTogglePinned: widget.onTogglePinned,
              onStop: widget.onStop,
              hasBottomSection: hasPermission,
            ),
            // Approval area (shown when waiting for permission)
            if (hasPermission)
              isCodexSession
                  ? (isPlanApproval
                        ? SessionCardCodexPlanApprovalArea(
                            statusColor: statusColor,
                            canOpenPlan: _extractPlanText(permission) != null,
                            onOpenPlan: () => _openPlanSheet(permission),
                            onApprove: () => widget.onApprove?.call(
                              permission.toolUseId,
                              clearContext: false,
                            ),
                            onReject: () =>
                                widget.onReject?.call(permission.toolUseId),
                          )
                        : isToolSuggestion
                        ? SessionCardToolSuggestionArea(
                            permission: permission,
                            statusColor: statusColor,
                            onTap: widget.onTap,
                          )
                        : hasQuestionPrompt
                        ? SessionCardAskUserArea(
                            permission: permission,
                            statusColor: statusColor,
                            preferQuestionIds: isCodexSession,
                            onAnswer: (result) => widget.onAnswer?.call(
                              permission.toolUseId,
                              result,
                            ),
                            onTap: widget.onTap,
                          )
                        : SessionCardToolApprovalArea(
                            permission: permission,
                            statusColor: statusColor,
                            isCodex: isCodexSession,
                            onApprove: () => widget.onApprove?.call(
                              permission.toolUseId,
                              clearContext: false,
                            ),
                            onApproveAlways: widget.onApproveAlways == null
                                ? null
                                : () => widget.onApproveAlways!(
                                    permission.toolUseId,
                                  ),
                            onReject: () =>
                                widget.onReject?.call(permission.toolUseId),
                          ))
                  : switch (permission.toolName) {
                      'AskUserQuestion' || 'McpElicitation'
                          when hasQuestionPrompt =>
                        SessionCardAskUserArea(
                          permission: permission,
                          statusColor: statusColor,
                          preferQuestionIds: isCodexSession,
                          onAnswer: (result) => widget.onAnswer?.call(
                            permission.toolUseId,
                            result,
                          ),
                          onTap: widget.onTap,
                        ),
                      'ExitPlanMode' => SessionCardPlanApprovalArea(
                        statusColor: statusColor,
                        planFeedbackController: _planFeedbackController,
                        canOpenPlan: _extractPlanText(permission) != null,
                        onOpenPlan: () => _openPlanSheet(permission),
                        onApprove: () => widget.onApprove?.call(
                          permission.toolUseId,
                          clearContext: false,
                        ),
                        onApproveClearContext: () => widget.onApprove?.call(
                          permission.toolUseId,
                          clearContext: true,
                        ),
                        onKeepPlanning: () {
                          final feedback = _planFeedbackController.text.trim();
                          widget.onReject?.call(
                            permission.toolUseId,
                            message: feedback.isNotEmpty ? feedback : null,
                          );
                          _planFeedbackController.clear();
                        },
                      ),
                      _ => SessionCardToolApprovalArea(
                        permission: permission,
                        statusColor: statusColor,
                        isCodex: isCodexSession,
                        onApprove: () => widget.onApprove?.call(
                          permission.toolUseId,
                          clearContext: false,
                        ),
                        onApproveAlways: () =>
                            widget.onApproveAlways?.call(permission.toolUseId),
                        onReject: () =>
                            widget.onReject?.call(permission.toolUseId),
                      ),
                    },
            Padding(
              padding: EdgeInsets.fromLTRB(12, hasPermission ? 8 : 1, 12, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (agentLabel != null) ...[
                    SessionAgentLabel(label: agentLabel),
                    const SizedBox(height: 3),
                  ],
                  if (showSecondaryMessage) ...[
                    Text(
                      displayMessage,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.32,
                        color: hasName
                            ? colorScheme.onSurfaceVariant
                            : colorScheme.onSurface,
                      ),
                      maxLines: hasName ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 5),
                  ] else if (!hasPermission) ...[
                    const SizedBox(height: 2),
                  ],
                  _RunningSessionCardFooter(
                    session: session,
                    projectName: projectName,
                    provider: provider,
                    providerStyle: providerStyle,
                    isCodexSession: isCodexSession,
                    elapsed: elapsed,
                    subagentBadgeCount: subagentBadgeCount,
                    backgroundBadgeCount: backgroundBadgeCount,
                    backgroundWorkColor: backgroundWorkColor,
                    isCompacting: session.status == 'compacting',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    final onShowActions = widget.onShowActions;
    if (onShowActions == null) return card;
    return AdaptiveContextMenuRegion(onOpen: onShowActions, child: card);
  }

  String _formatElapsed(String isoDate) {
    if (isoDate.isEmpty) return '';
    try {
      final dt = DateTime.parse(isoDate).toLocal();
      final diff = DateTime.now().difference(dt);
      if (diff.inSeconds < 60) return '${diff.inSeconds}s';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m';
      if (diff.inHours < 24) return '${diff.inHours}h';
      return '${diff.inDays}d';
    } catch (_) {
      return '';
    }
  }
}

class _RunningSessionCardHeader extends StatelessWidget {
  final String sessionId;
  final String? sessionName;
  final String? inlineMessage;
  final SessionVisualStatus visualStatus;
  final String? statusDetail;
  final Color statusColor;
  final bool isReadyUnseen;
  final int? inboxCount;
  final QueuedInputItem? queuedInput;
  final bool isPinned;
  final VoidCallback? onTogglePinned;
  final VoidCallback? onStop;
  final bool hasBottomSection;

  const _RunningSessionCardHeader({
    required this.sessionId,
    required this.sessionName,
    required this.inlineMessage,
    required this.visualStatus,
    required this.statusDetail,
    required this.statusColor,
    required this.isReadyUnseen,
    required this.inboxCount,
    required this.queuedInput,
    required this.isPinned,
    required this.onTogglePinned,
    required this.onStop,
    required this.hasBottomSection,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    final isNeedsYou = visualStatus.primary == SessionPrimaryStatus.needsYou;
    final hasPrimaryText = sessionName != null || inlineMessage != null;
    final alignTop = inlineMessage != null;
    final bottomPad = hasBottomSection ? 7.0 : 4.0;

    final statusTooltip = statusDetail != null
        ? '${visualStatus.label}: $statusDetail'
        : visualStatus.label;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(12, 8, 4, bottomPad),
              child: Row(
                crossAxisAlignment: alignTop
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: alignTop ? 3 : 0),
                    child: Tooltip(
                      message: statusTooltip,
                      child: Semantics(
                        label: statusTooltip,
                        child: SessionStatusDot(
                          key: ValueKey('session_card_status_dot_$sessionId'),
                          color: statusColor,
                          animate: visualStatus.animate,
                          glow: isReadyUnseen,
                          inPlanMode:
                              visualStatus.showPlanBadge &&
                              visualStatus.animate,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  if (sessionName != null)
                    Flexible(
                      child: Text(
                        sessionName!,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                          color: colorScheme.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    )
                  else if (inlineMessage != null)
                    Flexible(
                      child: Text(
                        inlineMessage!,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          height: 1.32,
                          color: colorScheme.onSurface,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    )
                  else if (!hasPrimaryText)
                    Flexible(
                      child: Text(
                        statusDetail ?? visualStatus.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: isReadyUnseen || isNeedsYou
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: statusColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (inboxCount != null)
            Padding(
              padding: EdgeInsets.fromLTRB(0, 6, 4, bottomPad),
              child: Center(child: SessionInboxBadge(count: inboxCount!)),
            ),
          if (queuedInput != null)
            Padding(
              padding: EdgeInsets.fromLTRB(0, 6, 0, bottomPad),
              child: Center(child: SessionQueuedInputBadge(item: queuedInput!)),
            ),
          SessionCardHeaderTapRegion(
            key: ValueKey('running_session_pin_${sessionId}_hit'),
            onTap: onTogglePinned,
            padding: EdgeInsets.fromLTRB(
              queuedInput != null ? 4 : 6,
              6,
              onStop != null ? 3 : 10,
              bottomPad,
            ),
            child: PinToggleButton(
              key: ValueKey('running_session_pin_${sessionId}_button'),
              isPinned: isPinned,
              onPressed: onTogglePinned,
              pinTooltip: l.pin,
              unpinTooltip: l.unpin,
            ),
          ),
          if (onStop != null)
            SessionCardHeaderTapRegion(
              key: const ValueKey('running_session_stop_hit'),
              onTap: onStop,
              padding: EdgeInsets.fromLTRB(3, 6, 10, bottomPad),
              child: RunningSessionStopButton(onPressed: onStop!),
            ),
        ],
      ),
    );
  }
}

class _RunningSessionCardFooter extends StatelessWidget {
  final SessionInfo session;
  final String projectName;
  final Provider provider;
  final ProviderStyle providerStyle;
  final bool isCodexSession;
  final String elapsed;
  final int subagentBadgeCount;
  final int backgroundBadgeCount;
  final Color backgroundWorkColor;
  final bool isCompacting;

  const _RunningSessionCardFooter({
    required this.session,
    required this.projectName,
    required this.provider,
    required this.providerStyle,
    required this.isCodexSession,
    required this.elapsed,
    required this.subagentBadgeCount,
    required this.backgroundBadgeCount,
    required this.backgroundWorkColor,
    required this.isCompacting,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).extension<AppColors>()!;
    final l = AppLocalizations.of(context);
    final isWorktree = session.worktreePath != null;
    final showBranch = SessionBranchChip.shouldShow(
      session.gitBranch,
      isWorktree: isWorktree,
    );
    final codexLeadingLabel =
        (session.status == 'running' || session.status == 'starting') &&
            session.resolvedPlanMode
        ? 'Planning'
        : null;
    final claudeOrAgModel =
        session.antigravitySettings?.modelSummary ?? session.model;
    final hasSettings = isCodexSession
        ? CodexEnvironmentSummary.hasCompactContent(
            leadingLabel: codexLeadingLabel,
            model: session.codexModel,
            serviceTier: session.codexServiceTier,
            approvalPolicy: session.codexApprovalPolicy,
            approvalsReviewer: session.codexApprovalsReviewer,
            sandboxMode: session.codexSandboxMode,
          )
        : SessionSettingsCompactSummary.hasVisibleContent(
            model: claudeOrAgModel,
            effort: session.claudeEffort,
            fastMode: session.claudeFastMode,
            ultracode: session.claudeUltracode,
            permissionMode: session.effectivePermissionMode,
            executionMode: session.resolvedExecutionMode.value,
            planMode: session.resolvedPlanMode,
            contextPercent: session.antigravitySettings?.contextUsage?.percent,
          );
    final hasRightBadges =
        isCompacting || subagentBadgeCount > 0 || backgroundBadgeCount > 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final branchMaxWidth =
            (constraints.maxWidth * (hasRightBadges ? 0.28 : 0.38)).clamp(
              44.0,
              144.0,
            );
        return Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 148),
                      child: SessionProjectBadge(
                        projectName: projectName,
                        provider: provider,
                        providerStyle: providerStyle,
                        heroTag: 'project_name_${session.id}',
                      ),
                    ),
                  ),
                  if (hasSettings) ...[
                    const SizedBox(width: 6),
                    Flexible(
                      child: isCodexSession
                          ? CodexEnvironmentSummary(
                              leadingLabel: codexLeadingLabel,
                              model: session.codexModel,
                              reasoningEffort:
                                  session.codexModelReasoningEffort,
                              serviceTier: session.codexServiceTier,
                              approvalPolicy: session.codexApprovalPolicy,
                              approvalsReviewer: session.codexApprovalsReviewer,
                              sandboxMode: session.codexSandboxMode,
                              showDefaultReasoning: false,
                              compact: true,
                              iconOnlyMeta: true,
                              singleLine: true,
                            )
                          : SessionSettingsCompactSummary(
                              model: claudeOrAgModel,
                              contextPercent: session
                                  .antigravitySettings
                                  ?.contextUsage
                                  ?.percent,
                              effort: session.claudeEffort,
                              fastMode: session.claudeFastMode,
                              ultracode: session.claudeUltracode,
                              permissionMode: session.effectivePermissionMode,
                              executionMode:
                                  session.resolvedExecutionMode.value,
                              planMode: session.resolvedPlanMode,
                            ),
                    ),
                  ],
                ],
              ),
            ),
            if (isCompacting) ...[
              const SizedBox(width: 6),
              Tooltip(
                message: 'Cleaning up context',
                child: Semantics(
                  label: 'Cleaning up context',
                  child: Icon(
                    Icons.compress,
                    key: const ValueKey('session_card_compacting_icon'),
                    size: 13,
                    color: backgroundWorkColor,
                  ),
                ),
              ),
            ],
            if (subagentBadgeCount > 0) ...[
              const SizedBox(width: 5),
              SessionCountBadge(
                key: const ValueKey('session_card_subagent_badge'),
                icon: Icons.hub_outlined,
                count: subagentBadgeCount,
                label: l.sessionCardBackgroundAgents(subagentBadgeCount),
                color: backgroundWorkColor,
              ),
            ],
            if (backgroundBadgeCount > 0) ...[
              const SizedBox(width: 4),
              SessionCountBadge(
                key: const ValueKey('session_card_background_badge'),
                icon: Icons.layers_outlined,
                count: backgroundBadgeCount,
                label: l.sessionCardBackgroundTasks(backgroundBadgeCount),
                color: backgroundWorkColor,
              ),
            ],
            if (showBranch) ...[
              const SizedBox(width: 6),
              SessionBranchChip(
                branch: session.gitBranch,
                isWorktree: isWorktree,
                maxWidth: branchMaxWidth,
              ),
            ],
            if (elapsed.isNotEmpty) ...[
              const SizedBox(width: 6),
              Text(
                elapsed,
                style: TextStyle(
                  fontSize: 11,
                  color: appColors.subtleText,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
