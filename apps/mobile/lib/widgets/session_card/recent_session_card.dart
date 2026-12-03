import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../models/messages.dart';
import '../../theme/app_theme.dart';
import '../../theme/provider_style.dart';
import '../../utils/command_parser.dart';
import '../adaptive_context_menu.dart';
import '../codex_environment_summary.dart';
import '../pin_toggle_button.dart';
import 'header_widgets.dart';

class RecentSessionCard extends StatelessWidget {
  final RecentSession session;
  final String? projectNameOverride;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final ValueChanged<Offset?>? onShowActions;
  final bool hideProjectBadge;
  final SessionDisplayMode displayMode;
  final String? draftText;
  final bool isProcessing;
  final bool isSelected;
  final bool isPinned;
  final VoidCallback? onTogglePinned;

  /// Search text to highlight; also enables the "matched in" row for
  /// [RecentSession.searchMatch] fields the card does not otherwise show.
  final String? highlightQuery;

  const RecentSessionCard({
    super.key,
    required this.session,
    this.projectNameOverride,
    required this.onTap,
    this.onLongPress,
    this.onShowActions,
    this.hideProjectBadge = false,
    this.displayMode = SessionDisplayMode.first,
    this.draftText,
    this.isProcessing = false,
    this.isSelected = false,
    this.isPinned = false,
    this.onTogglePinned,
    this.highlightQuery,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final appColors = theme.extension<AppColors>()!;
    final provider = providerFromRaw(session.provider);
    final providerStyle = providerStyleFor(context, provider);
    final isCodex = session.provider == 'codex';
    final agentLabel = formatSessionAgentLabel(
      session.agentNickname,
      session.agentRole,
    );
    final dateStr = _formatCompactDate(
      session.modified.isNotEmpty ? session.modified : session.created,
    );
    final query = highlightQuery?.trim() ?? '';
    final highlightStyle = TextStyle(
      backgroundColor: colorScheme.tertiaryContainer,
      color: colorScheme.onTertiaryContainer,
    );
    final matchRow = query.isEmpty
        ? null
        : _searchMatchRow(context, query, highlightStyle);
    final sessionName = session.name?.trim();
    final hasName = sessionName != null && sessionName.isNotEmpty;
    final hasDraft = draftText != null && draftText!.isNotEmpty;
    final displayBody = _displayTextForMode(session, displayMode);
    final isDuplicateBody =
        hasName &&
        !hasDraft &&
        isDuplicateSessionPreview(sessionName, displayBody);
    final showSecondaryBody =
        hasName && (hasDraft || (!isDuplicateBody && displayBody.isNotEmpty));
    final showBranch = SessionBranchChip.shouldShow(session.gitBranch);
    final hasCodexSummary =
        isCodex &&
        CodexEnvironmentSummary.hasCompactContent(
          model: session.codexModel,
          serviceTier: session.codexServiceTier,
          approvalPolicy: session.codexApprovalPolicy,
          approvalsReviewer: session.codexApprovalsReviewer,
          sandboxMode: session.codexSandboxMode,
          showApprovalMode: false,
        );

    final card = Card(
      margin: const EdgeInsets.symmetric(vertical: 3, horizontal: 0),
      elevation: 0,
      color: colorScheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isSelected
              ? colorScheme.primary.withValues(alpha: 0.9)
              : colorScheme.outlineVariant.withValues(alpha: 0.45),
          width: isSelected ? 2.2 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isProcessing ? null : onTap,
        onLongPress: isProcessing || onShowActions != null ? null : onLongPress,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title Row (or primary body when unnamed)
                  Row(
                    crossAxisAlignment: hasName
                        ? CrossAxisAlignment.center
                        : CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: hasName
                            ? Text.rich(
                                TextSpan(
                                  children: highlightSearchSpans(
                                    sessionName,
                                    query,
                                    highlightStyle,
                                  ),
                                ),
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  height: 1.25,
                                  color: colorScheme.onSurface,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              )
                            : hasDraft
                            ? _RecentDraftRow(
                                draftText: draftText!,
                                maxLines: 2,
                              )
                            : Text.rich(
                                TextSpan(
                                  children: highlightSearchSpans(
                                    displayBody,
                                    query,
                                    highlightStyle,
                                  ),
                                ),
                                style: TextStyle(
                                  fontSize: 13.5,
                                  height: 1.32,
                                  color: colorScheme.onSurface,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                      ),
                      // Sessions that cannot be pinned (Antigravity) show no
                      // pin at all rather than a dead button.
                      if (onTogglePinned != null || isPinned) ...[
                        const SizedBox(width: 6),
                        PinToggleButton(
                          key: ValueKey(
                            'recent_session_pin_${session.sessionId}_button',
                          ),
                          isPinned: isPinned,
                          onPressed: onTogglePinned,
                          pinTooltip: AppLocalizations.of(context).pin,
                          unpinTooltip: AppLocalizations.of(context).unpin,
                        ),
                      ],
                    ],
                  ),
                  if (agentLabel != null) ...[
                    const SizedBox(height: 3),
                    SessionAgentLabel(label: agentLabel),
                  ],
                  if (showSecondaryBody) ...[
                    const SizedBox(height: 3),
                    if (hasDraft)
                      _RecentDraftRow(draftText: draftText!, maxLines: 1)
                    else
                      Text.rich(
                        TextSpan(
                          children: highlightSearchSpans(
                            displayBody,
                            query,
                            highlightStyle,
                          ),
                        ),
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.32,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                  if (matchRow != null) ...[
                    const SizedBox(height: 4),
                    matchRow,
                  ],
                  const SizedBox(height: 5),
                  // Compact Footer: project badge + codex meta + branch + date
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final branchMaxWidth = (constraints.maxWidth * 0.38)
                          .clamp(48.0, 144.0);
                      return Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                if (!hideProjectBadge) ...[
                                  Flexible(
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 148,
                                      ),
                                      child: SessionProjectBadge(
                                        projectName:
                                            projectNameOverride ??
                                            session.projectName,
                                        provider: provider,
                                        providerStyle: providerStyle,
                                      ),
                                    ),
                                  ),
                                  if (hasCodexSummary) const SizedBox(width: 6),
                                ] else ...[
                                  ProviderIcon(
                                    provider,
                                    size: 12,
                                    color: providerStyle.foreground,
                                  ),
                                  if (hasCodexSummary) const SizedBox(width: 5),
                                ],
                                if (hasCodexSummary)
                                  Flexible(
                                    child: CodexEnvironmentSummary(
                                      model: session.codexModel,
                                      reasoningEffort:
                                          session.codexModelReasoningEffort,
                                      serviceTier: session.codexServiceTier,
                                      approvalPolicy:
                                          session.codexApprovalPolicy,
                                      approvalsReviewer:
                                          session.codexApprovalsReviewer,
                                      sandboxMode: session.codexSandboxMode,
                                      showDefaultReasoning: false,
                                      showApprovalMode: false,
                                      compact: true,
                                      iconOnlyMeta: true,
                                      singleLine: true,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (showBranch) ...[
                            const SizedBox(width: 6),
                            SessionBranchChip(
                              branch: session.gitBranch,
                              maxWidth: branchMaxWidth,
                            ),
                          ],
                          if (dateStr.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            Text(
                              dateStr,
                              style: TextStyle(
                                fontSize: 11,
                                color: appColors.subtleText,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            if (isProcessing)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colorScheme.surface.withValues(alpha: 0.55),
                  ),
                  child: const Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.2),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    if (isProcessing || onShowActions == null) return card;
    return AdaptiveContextMenuRegion(onOpen: onShowActions!, child: card);
  }

  /// "Matched: `field`" row for a search hit the card does not show.
  Widget? _searchMatchRow(
    BuildContext context,
    String query,
    TextStyle highlightStyle,
  ) {
    final match = session.searchMatch;
    if (match == null) return null;
    final l = AppLocalizations.of(context);
    final (label, text) = switch (match.field) {
      RecentSessionSearchField.content => (l.recentMatchContent, match.snippet),
      RecentSessionSearchField.firstPrompt
          when displayMode != SessionDisplayMode.first =>
        (l.recentMatchFirstPrompt, session.firstPrompt),
      RecentSessionSearchField.lastPrompt
          when displayMode != SessionDisplayMode.last =>
        (l.recentMatchLastPrompt, session.lastPrompt),
      RecentSessionSearchField.summary
          when displayMode != SessionDisplayMode.summary =>
        (l.recentMatchSummary, session.summary),
      RecentSessionSearchField.project when hideProjectBadge => (
        l.recentMatchProject,
        session.projectPath,
      ),
      _ => (null, null),
    };
    if (label == null) return null;
    final appColors = Theme.of(context).extension<AppColors>()!;
    final snippet = text == null ? '' : _snippetAround(text, query);
    return Row(
      key: ValueKey('recent_session_match_${session.sessionId}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1, right: 4),
          child: Icon(Icons.search, size: 13, color: appColors.subtleText),
        ),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: snippet.isEmpty
                      ? l.recentMatchedIn(label)
                      : '${l.recentMatchedIn(label)}  ',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                ...highlightSearchSpans(snippet, query, highlightStyle),
              ],
            ),
            style: TextStyle(fontSize: 12, color: appColors.subtleText),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  static String _snippetAround(String text, String query) {
    final flat = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    final index = flat.toLowerCase().indexOf(query.toLowerCase());
    if (index <= 30) return flat;
    return '…${flat.substring(index - 30)}';
  }

  static String _displayTextForMode(
    RecentSession session,
    SessionDisplayMode mode,
  ) {
    final String raw;
    switch (mode) {
      case SessionDisplayMode.first:
        raw = session.firstPrompt.isNotEmpty
            ? session.firstPrompt
            : session.displayText;
      case SessionDisplayMode.last:
        final text = session.lastPrompt ?? session.firstPrompt;
        raw = text.isNotEmpty ? text : '(no description)';
      case SessionDisplayMode.summary:
        final text = session.summary ?? session.firstPrompt;
        raw = text.isNotEmpty ? text : '(no description)';
    }
    return formatCommandText(raw);
  }

  String _formatCompactDate(String isoDate) {
    if (isoDate.isEmpty) return '';
    try {
      final dt = DateTime.parse(isoDate).toLocal();
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final dtDate = DateTime(dt.year, dt.month, dt.day);

      if (dtDate == today) {
        return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
      }
      if (dt.year != now.year) {
        return '${dt.year}/${dt.month}/${dt.day}';
      }
      return '${dt.month}/${dt.day}';
    } catch (_) {
      return '';
    }
  }
}

class _RecentDraftRow extends StatelessWidget {
  final String draftText;
  final int maxLines;

  const _RecentDraftRow({required this.draftText, required this.maxLines});

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).extension<AppColors>()!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1, right: 5),
          child: Icon(Icons.edit_note, size: 15, color: appColors.subtleText),
        ),
        Expanded(
          child: Text(
            draftText,
            style: TextStyle(
              fontSize: 13,
              fontStyle: FontStyle.italic,
              color: appColors.subtleText,
              height: 1.32,
            ),
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// Split [text] into spans, applying [highlightStyle] to case-insensitive
/// occurrences of [query].
List<TextSpan> highlightSearchSpans(
  String text,
  String query,
  TextStyle highlightStyle,
) {
  if (query.isEmpty || text.isEmpty) return [TextSpan(text: text)];
  final lowerText = text.toLowerCase();
  final lowerQuery = query.toLowerCase();
  // Lower-casing can change length for some scripts; fall back to no
  // highlight rather than misaligned ranges.
  if (lowerText.length != text.length) return [TextSpan(text: text)];
  final spans = <TextSpan>[];
  var start = 0;
  while (true) {
    final index = lowerText.indexOf(lowerQuery, start);
    if (index < 0) break;
    if (index > start) spans.add(TextSpan(text: text.substring(start, index)));
    spans.add(
      TextSpan(
        text: text.substring(index, index + query.length),
        style: highlightStyle,
      ),
    );
    start = index + query.length;
  }
  if (start < text.length) spans.add(TextSpan(text: text.substring(start)));
  return spans;
}
