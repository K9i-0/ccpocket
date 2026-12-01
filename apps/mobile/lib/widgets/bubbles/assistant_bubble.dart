import 'dart:async';
import 'dart:convert';

import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/bridge_cubits.dart';
import '../../models/messages.dart';
import '../../router/app_router.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_theme.dart';
import '../../theme/code_text_style.dart';
import '../../utils/structured_error_inference.dart';
import '../../utils/diff_parser.dart';
import '../../utils/tool_categories.dart';
import '../../utils/codex_plan_update.dart';
import '../../features/file_peek/file_path_syntax.dart';
import '../../features/generated_image_preview/generated_image_preview_item.dart';
import '../../features/generated_image_preview/generated_image_preview_mapper.dart';
import '../../features/generated_image_preview/widgets/generated_image_chat_group.dart';
import 'error_bubble.dart';
import '../plan_detail_sheet.dart';
import '../google_search_text_selection.dart';
import '../markdown/ccpocket_markdown.dart';
import 'inline_edit_diff.dart';
import 'message_action_bar.dart';
import 'plan_card.dart';
import '../../utils/session_tools.dart';
import 'session_tool_card.dart';
import 'swarm_post_card.dart';
import 'thinking_bubble.dart';
import 'todo_write_widget.dart';
import '../app_toast.dart';

const _imageGenerationToolName = 'ImageGeneration';

class AssistantBubble extends StatefulWidget {
  final AssistantServerMessage message;

  /// Pre-resolved plan text extracted from a Write tool in a *different*
  /// AssistantMessage.  When the real SDK writes the plan to a file via the
  /// Write tool, ExitPlanMode and Write are in separate messages, so the
  /// bubble's own [message.content] won't contain the plan text.
  final String? resolvedPlanText;

  /// Callback for tapping file paths in markdown content.
  final FilePathTapCallback? onFileTap;
  final VoidCallback? onFork;
  final Set<String> hiddenToolUseIds;

  /// Bridge HTTP origin used to load images attached to the message.
  final String? httpBaseUrl;
  final String? documentId;
  final int documentOrder;

  const AssistantBubble({
    super.key,
    required this.message,
    this.resolvedPlanText,
    this.onFileTap,
    this.httpBaseUrl,
    this.onFork,
    this.hiddenToolUseIds = const {},
    this.documentId,
    this.documentOrder = 0,
  });

  @override
  State<AssistantBubble> createState() => _AssistantBubbleState();
}

class _AssistantBubbleState extends State<AssistantBubble> {
  bool _plainTextMode = false;

  String _allText() {
    return widget.message.message.content
        .whereType<TextContent>()
        .map((c) => c.text)
        .join('\n\n');
  }

  @override
  Widget build(BuildContext context) {
    final contents = widget.message.message.content
        .where(
          (content) =>
              content is! ThinkingContent || content.thinking.trim().isNotEmpty,
        )
        .toList(growable: false);
    final hasTextContent = contents.any((c) => c is TextContent);
    final hasPlanExit = contents.any(
      (c) => c is ToolUseContent && c.name == 'ExitPlanMode',
    );
    final allText = _allText();
    // Only infer structured errors from short, text-only messages that are
    // likely actual error messages from the CLI — not long assistant prose
    // that happens to contain keywords like "oauth" or "credentials".
    final inferredErrorCode = allText.length <= 500
        ? inferStructuredErrorCode(message: allText)
        : null;
    final hasOnlyTextContent =
        contents.isNotEmpty && contents.every((c) => c is TextContent);

    if (hasOnlyTextContent && inferredErrorCode != null) {
      return ErrorBubble(
        message: ErrorMessage(message: allText, errorCode: inferredErrorCode),
      );
    }

    if (hasPlanExit) {
      return _PlanLayout(
        contents: contents,
        hasTextContent: hasTextContent,
        resolvedPlanText: widget.resolvedPlanText,
        allText: allText,
        plainTextMode: _plainTextMode,
        onFileTap: widget.onFileTap,
        onFork: widget.onFork,
        hiddenToolUseIds: widget.hiddenToolUseIds,
        documentId: widget.documentId,
        documentOrder: widget.documentOrder,
        onTogglePlainText: () {
          setState(() => _plainTextMode = !_plainTextMode);
        },
      );
    }

    final imageItems = widget.message.images.isEmpty
        ? const <GeneratedImagePreviewItem>[]
        : generatedImageItemsFromAssistantImages(
            widget.message.images,
            messageKey: widget.message.messageUuid ?? widget.message.message.id,
            httpBaseUrl: widget.httpBaseUrl,
          );

    return _DefaultLayout(
      contents: contents,
      imageItems: imageItems,
      hasTextContent: hasTextContent,
      plainTextMode: _plainTextMode,
      allText: allText,
      onFileTap: widget.onFileTap,
      onFork: widget.onFork,
      hiddenToolUseIds: widget.hiddenToolUseIds,
      documentId: widget.documentId,
      documentOrder: widget.documentOrder,
      onTogglePlainText: () {
        setState(() => _plainTextMode = !_plainTextMode);
      },
    );
  }
}

class _PlanLayout extends StatelessWidget {
  final List<AssistantContent> contents;
  final bool hasTextContent;
  final String? resolvedPlanText;
  final String allText;
  final bool plainTextMode;
  final FilePathTapCallback? onFileTap;
  final VoidCallback? onFork;
  final VoidCallback onTogglePlainText;
  final Set<String> hiddenToolUseIds;
  final String? documentId;
  final int documentOrder;

  const _PlanLayout({
    required this.contents,
    required this.hasTextContent,
    required this.resolvedPlanText,
    required this.allText,
    required this.plainTextMode,
    this.onFileTap,
    this.onFork,
    required this.hiddenToolUseIds,
    this.documentId,
    this.documentOrder = 0,
    required this.onTogglePlainText,
  });

  @override
  Widget build(BuildContext context) {
    var originalPlanText = contents
        .whereType<TextContent>()
        .map((c) => c.text)
        .join('\n\n');

    // Real SDK: plan is written to a file via Write tool in a *different*
    // AssistantMessage.  Use resolvedPlanText (pre-extracted from all entries)
    // when TextContent doesn't look like an actual plan (< 10 lines).
    if (originalPlanText.split('\n').length < 10 && resolvedPlanText != null) {
      originalPlanText = resolvedPlanText!;
    }
    if (originalPlanText.trim().isEmpty) {
      for (final content in contents) {
        if (content is ToolUseContent && content.name == 'ExitPlanMode') {
          final plan = content.input['plan']?.toString();
          if (plan != null && plan.isNotEmpty) {
            originalPlanText = plan;
            break;
          }
        }
      }
    }

    var contentIndex = 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Render thinking blocks and non-ExitPlanMode tool uses
        for (final content in contents)
          switch (content) {
            ThinkingContent(:final thinking) => ThinkingBubble(
              thinking: thinking,
            ),
            ToolUseContent(:final id, :final name, :final input) =>
              name == 'ExitPlanMode' ||
                      name == _imageGenerationToolName &&
                          hiddenToolUseIds.contains(id)
                  ? const SizedBox.shrink()
                  : ToolUseTile(
                      toolUseId: id,
                      name: name,
                      input: input,
                      onFileTap: onFileTap,
                      documentId: documentId != null
                          ? '$documentId:swarm:${id.isNotEmpty ? id : contentIndex}'
                          : null,
                      documentOrder: documentOrder + contentIndex++,
                    ),
            TextContent() => const SizedBox.shrink(),
          },
        PlanCard(
          planText: originalPlanText,
          onFileTap: onFileTap,
          documentId: documentId,
          documentOrder: documentOrder + contentIndex,
          onViewFullPlan: () => showPlanDetailSheet(
            context,
            originalPlanText,
            onFileTap: onFileTap,
          ),
        ),
        if (hasTextContent)
          MessageActionBar(
            textToCopy: allText,
            isPlainTextMode: plainTextMode,
            onFork: onFork,
            onTogglePlainText: onTogglePlainText,
          ),
      ],
    );
  }
}

class _DefaultLayout extends StatelessWidget {
  final List<AssistantContent> contents;
  final List<GeneratedImagePreviewItem> imageItems;
  final bool hasTextContent;
  final bool plainTextMode;
  final String allText;
  final FilePathTapCallback? onFileTap;
  final VoidCallback? onFork;
  final VoidCallback onTogglePlainText;
  final Set<String> hiddenToolUseIds;
  final String? documentId;
  final int documentOrder;

  const _DefaultLayout({
    required this.contents,
    this.imageItems = const [],
    required this.hasTextContent,
    required this.plainTextMode,
    required this.allText,
    this.onFileTap,
    this.onFork,
    required this.hiddenToolUseIds,
    this.documentId,
    this.documentOrder = 0,
    required this.onTogglePlainText,
  });

  @override
  Widget build(BuildContext context) {
    final fileSuffixes = onFileTap != null
        ? FilePathSyntax.cachedSuffixSet(context.watch<FileListCubit>().state)
        : const <String>{};
    var textIndex = 0;
    var contentIndex = 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final content in contents)
          switch (content) {
            TextContent(:final text) => _buildTextContent(
              context,
              text,
              fileSuffixes,
              textIndex++,
              contentIndex++,
            ),
            ToolUseContent(:final id, :final name, :final input) =>
              name == _imageGenerationToolName && hiddenToolUseIds.contains(id)
                  ? const SizedBox.shrink()
                  : name == 'TodoWrite' || isCodexUpdatePlanTool(name)
                  ? TodoWriteWidget(input: input)
                  : ToolUseTile(
                      toolUseId: id,
                      name: name,
                      input: input,
                      onFileTap: onFileTap,
                      documentId: documentId != null
                          ? '$documentId:swarm:${id.isNotEmpty ? id : contentIndex}'
                          : null,
                      documentOrder: documentOrder + contentIndex++,
                    ),
            ThinkingContent(:final thinking) => ThinkingBubble(
              thinking: thinking,
            ),
          },
        if (imageItems.isNotEmpty) GeneratedImageChatGroup(items: imageItems),
        if (hasTextContent)
          MessageActionBar(
            textToCopy: allText,
            isPlainTextMode: plainTextMode,
            onFork: onFork,
            onTogglePlainText: onTogglePlainText,
          ),
      ],
    );
  }

  Widget _buildTextContent(
    BuildContext context,
    String text,
    Set<String> fileSuffixes,
    int textIndex,
    int contentIndex,
  ) {
    final planInput = plainTextMode ? null : codexPlanUpdateInputFromText(text);
    if (planInput != null) {
      return TodoWriteWidget(input: planInput);
    }

    final textDocId = documentId != null ? '$documentId:text:$textIndex' : null;
    final textDocOrder = documentOrder + contentIndex;

    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.bubbleMarginV,
        horizontal: AppSpacing.bubbleMarginH,
      ),
      child: plainTextMode
          ? CcpocketSelectableText(
              text,
              documentId: textDocId != null ? 'plain:$textDocId' : null,
              documentOrder: textDocOrder,
              style: Theme.of(context).textTheme.bodyMedium,
            )
          : CcpocketMarkdown(
              data: text,
              documentId: textDocId,
              documentOrder: textDocOrder,
              onFileTap: onFileTap,
              knownPathSuffixes: fileSuffixes,
              useChatLinkHandler: true,
              useChatImageBuilder: true,
            ),
    );
  }
}

class ToolUseTile extends StatefulWidget {
  final String toolUseId;
  final String name;
  final Map<String, dynamic> input;
  final FilePathTapCallback? onFileTap;
  final String? documentId;
  final int documentOrder;
  const ToolUseTile({
    super.key,
    this.toolUseId = '',
    required this.name,
    required this.input,
    this.onFileTap,
    this.documentId,
    this.documentOrder = 0,
  });

  @override
  State<ToolUseTile> createState() => _ToolUseTileState();
}

/// Three-level expansion state for tool use content (non-edit tools).
/// Edit tools use only [collapsed] and [expanded].
enum ToolUseExpansion { collapsed, preview, expanded }

class _ToolUseTileState extends State<ToolUseTile> {
  late ToolUseExpansion _expansion;
  bool _restoredFromStorage = false;

  late final ToolCategory _category = categorizeToolName(widget.name);
  late final DiffFile? _editDiff = synthesizeEditToolDiff(
    widget.name,
    widget.input,
  );

  bool get _isEditTool => _editDiff != null;

  @override
  void initState() {
    super.initState();
    _expansion = _defaultExpansion;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_restoredFromStorage) return;
    _restoredFromStorage = true;

    final saved = PageStorage.maybeOf(context)
        ?.readState(context, identifier: _storageKey);
    // Backwards-compat: legacy bool values
    if (saved is bool) {
      _expansion = saved
          ? ToolUseExpansion.expanded
          : ToolUseExpansion.collapsed;
      return;
    }
    if (saved is String) {
      for (final value in ToolUseExpansion.values) {
        if (value.name == saved) {
          _expansion = value;
          return;
        }
      }
    }
    // Unknown saved value (e.g. corrupt storage) → fall back to default
    _expansion = _defaultExpansion;
  }

  String _inputSummary() {
    return getToolSummary(_category, widget.input);
  }

  void _copyContent() {
    final inputStr = const JsonEncoder.withIndent('  ').convert(widget.input);
    Clipboard.setData(ClipboardData(text: '${widget.name}\n$inputStr'));
    AppToast.of(context).show(
      AppLocalizations.of(context).copied,
      duration: const Duration(seconds: 1),
    );
  }

  void _cycleExpansion() {
    setState(() {
      if (_isEditTool) {
        // Edit tools: 2-state toggle (collapsed ↔ expanded)
        _expansion = _expansion == ToolUseExpansion.collapsed
            ? ToolUseExpansion.expanded
            : ToolUseExpansion.collapsed;
      } else {
        // Non-edit tools: 3-state cycle
        _expansion = switch (_expansion) {
          ToolUseExpansion.collapsed => ToolUseExpansion.preview,
          ToolUseExpansion.preview => ToolUseExpansion.expanded,
          ToolUseExpansion.expanded => ToolUseExpansion.collapsed,
        };
      }
    });
    _persistExpandedState();
    HapticFeedback.selectionClick();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.name == _imageGenerationToolName) {
      return _ImageGenerationToolUseStatus(
        input: widget.input,
        onLongPress: _copyContent,
      );
    }
    if (widget.name == swarmPostToolName) {
      return SwarmPostCard(
        input: widget.input,
        onFileTap: widget.onFileTap,
        documentId: widget.documentId,
        documentOrder: widget.documentOrder,
      );
    }
    if (isSessionToolName(widget.name)) {
      return SessionToolCard(name: widget.name, input: widget.input);
    }

    if (_expansion == ToolUseExpansion.collapsed) {
      return _ToolUseCollapsed(
        name: widget.name,
        category: _category,
        inputSummary: _inputSummary(),
        onTap: _cycleExpansion,
        onLongPress: _copyContent,
      );
    }
    return _ToolUseCard(
      name: widget.name,
      input: widget.input,
      category: _category,
      inputSummary: _inputSummary(),
      editDiff: _editDiff,
      expansion: _expansion,
      onTap: _cycleExpansion,
      onLongPress: _copyContent,
      onOpenGitScreen: _openGitScreen,
    );
  }

  void _openGitScreen() {
    final diff = _editDiff;
    if (diff == null) return;
    final diffText = widget.name == 'FileChange'
        ? (combineFileChangeDiffs(widget.input) ?? reconstructUnifiedDiff(diff))
        : reconstructUnifiedDiff(diff);
    final filePath = diff.filePath.split('/').lastOrNull ?? diff.filePath;
    context.router.push(GitRoute(initialDiff: diffText, title: filePath));
  }

  String get _storageKey {
    if (widget.toolUseId.isNotEmpty) return 'tool_use:${widget.toolUseId}';
    final encoded = const JsonEncoder().convert(widget.input);
    return 'tool_use_fallback:${widget.name}:${encoded.hashCode}';
  }

  ToolUseExpansion get _defaultExpansion =>
      _isEditTool ? ToolUseExpansion.expanded : ToolUseExpansion.collapsed;

  void _persistExpandedState() {
    PageStorage.maybeOf(context)
        ?.writeState(context, _expansion.name, identifier: _storageKey);
  }
}

class _ImageGenerationToolUseStatus extends StatelessWidget {
  final Map<String, dynamic> input;
  final VoidCallback onLongPress;

  const _ImageGenerationToolUseStatus({
    required this.input,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).extension<AppColors>()!;
    final colorScheme = Theme.of(context).colorScheme;
    final status = input['status']?.toString();
    final revisedPrompt = input['revisedPrompt']?.toString();
    final subtitle = revisedPrompt != null && revisedPrompt.isNotEmpty
        ? revisedPrompt
        : status?.replaceAll('_', ' ');

    return Padding(
      key: const ValueKey('image_generation_tool_use_status'),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.bubbleMarginH,
        vertical: 1,
      ),
      child: InkWell(
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              Icon(Icons.auto_awesome, size: 13, color: colorScheme.secondary),
              const SizedBox(width: 7),
              const Text(
                'Generating image',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              if (subtitle != null && subtitle.isNotEmpty) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    subtitle,
                    style: TextStyle(fontSize: 11, color: appColors.subtleText),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ] else
                const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolUseCollapsed extends StatelessWidget {
  final String name;
  final ToolCategory category;
  final String inputSummary;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _ToolUseCollapsed({
    required this.name,
    required this.category,
    required this.inputSummary,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).extension<AppColors>()!;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.bubbleMarginH,
        vertical: 1,
      ),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              // Category icon
              Icon(
                getToolCategoryIcon(category),
                size: 12,
                color: getToolCategoryColor(category, appColors),
              ),
              const SizedBox(width: 6),
              // Tool name
              Text(
                name,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              // Input summary
              Expanded(
                child: Text(
                  inputSummary,
                  style: TextStyle(fontSize: 11, color: appColors.subtleText),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(Icons.chevron_right, size: 14, color: appColors.subtleText),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolUseCard extends StatefulWidget {
  final String name;
  final Map<String, dynamic> input;
  final ToolCategory category;
  final String inputSummary;
  final DiffFile? editDiff;
  final ToolUseExpansion expansion;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onOpenGitScreen;

  static const _previewLines = 5;

  const _ToolUseCard({
    required this.name,
    required this.input,
    required this.category,
    required this.inputSummary,
    required this.editDiff,
    required this.expansion,
    required this.onTap,
    required this.onLongPress,
    required this.onOpenGitScreen,
  });

  @override
  State<_ToolUseCard> createState() => _ToolUseCardState();
}

class _ToolUseCardState extends State<_ToolUseCard> {
  Timer? _copiedResetTimer;
  bool _copied = false;

  @override
  void dispose() {
    _copiedResetTimer?.cancel();
    super.dispose();
  }

  void _handleCopy() {
    widget.onLongPress();
    _copiedResetTimer?.cancel();
    setState(() => _copied = true);
    _copiedResetTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final appColors = theme.extension<AppColors>()!;
    final l = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final diffFile = widget.editDiff;
    final chevronIcon = widget.expansion == ToolUseExpansion.expanded
        ? Icons.expand_less
        : Icons.expand_more;
    final cardBg = isDark ? cs.surfaceContainerLow : cs.surfaceContainerLowest;
    final borderColor = cs.outlineVariant.withValues(alpha: 0.85);
    final dividerColor = cs.outlineVariant.withValues(alpha: 0.6);

    return Container(
      margin: const EdgeInsets.symmetric(
        vertical: 2,
        horizontal: AppSpacing.bubbleMarginH,
      ),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            key: const ValueKey('tool_use_card_header'),
            onTap: widget.onTap,
            onLongPress: widget.onLongPress,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 8, 6),
              child: Row(
                children: [
                  Icon(
                    getToolCategoryIcon(widget.category),
                    size: 14,
                    color: getToolCategoryColor(widget.category, appColors),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.name,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      widget.inputSummary,
                      style: TextStyle(
                        fontSize: 11,
                        color: appColors.subtleText,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (diffFile != null) ...[
                    _DiffStatsMini(diffFile: diffFile, appColors: appColors),
                    const SizedBox(width: 4),
                  ],
                  IconButton(
                    key: const ValueKey('tool_use_copy_button'),
                    icon: Icon(
                      _copied ? Icons.check : Icons.copy_outlined,
                      size: 14,
                    ),
                    color: _copied ? cs.primary : appColors.subtleText,
                    tooltip: _copied
                        ? (l?.copied ?? 'Copied')
                        : (l?.copy ?? 'Copy'),
                    onPressed: _handleCopy,
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints.tightFor(
                      width: 26,
                      height: 24,
                    ),
                  ),
                  Icon(chevronIcon, size: 16, color: appColors.subtleText),
                ],
              ),
            ),
          ),
          Divider(height: 1, color: dividerColor),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: diffFile != null
                ? InlineEditDiff(
                    diffFile: diffFile,
                    onTapFullDiff: widget.onOpenGitScreen,
                  )
                : _ToolUseInputBody(
                    category: widget.category,
                    input: widget.input,
                    expansion: widget.expansion,
                    onTapMore: widget.onTap,
                  ),
          ),
        ],
      ),
    );
  }
}

class _ToolUseInputBody extends StatelessWidget {
  final ToolCategory category;
  final Map<String, dynamic> input;
  final ToolUseExpansion expansion;
  final VoidCallback onTapMore;

  const _ToolUseInputBody({
    required this.category,
    required this.input,
    required this.expansion,
    required this.onTapMore,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).extension<AppColors>()!;
    final codeSettings = codeTextSettingsOf(context);
    final codeFontSize = (codeSettings.fontSize - 1).clamp(
      minCodeFontSize,
      maxCodeFontSize,
    );
    final fullText = getToolFullInput(category, input);
    final lines = fullText.split('\n');
    final hasMore = lines.length > _ToolUseCard._previewLines;

    if (expansion == ToolUseExpansion.expanded) {
      return GoogleSearchSelectionArea(
        child: Text(
          fullText,
          style: codeSettings.style(
            fontSize: codeFontSize,
            color: appColors.toolResultTextExpanded,
            height: 1.4,
          ),
        ),
      );
    }

    // preview
    final previewText = hasMore
        ? lines.take(_ToolUseCard._previewLines).join('\n')
        : fullText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GoogleSearchSelectionArea(
          child: Text(
            previewText,
            style: codeSettings.style(
              fontSize: codeFontSize,
              color: appColors.toolResultText,
              height: 1.4,
            ),
            maxLines: _ToolUseCard._previewLines,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (hasMore)
          GestureDetector(
            onTap: onTapMore,
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '... ${lines.length - _ToolUseCard._previewLines} more lines',
                style: TextStyle(
                  fontSize: 10,
                  fontStyle: FontStyle.italic,
                  color: appColors.subtleText,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Inline +N -M stats shown in the card header for edit tools.
class _DiffStatsMini extends StatelessWidget {
  final DiffFile diffFile;
  final AppColors appColors;

  const _DiffStatsMini({required this.diffFile, required this.appColors});

  @override
  Widget build(BuildContext context) {
    final stats = diffFile.stats;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (stats.added > 0)
          Text(
            '+${stats.added}',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: appColors.diffAdditionText,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        if (stats.added > 0 && stats.removed > 0) const SizedBox(width: 3),
        if (stats.removed > 0)
          Text(
            '-${stats.removed}',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: appColors.diffDeletionText,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
      ],
    );
  }
}
