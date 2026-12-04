import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:image_picker/image_picker.dart';

import '../../github/state/github_selection_state.dart';
import '../../github/widgets/github_selection_cards.dart';
import '../../media_feedback/media_feedback_scope.dart';
import '../../media_feedback/media_feedback_send.dart';
import '../../media_feedback/state/media_feedback_state.dart';
import '../../media_feedback/widgets/media_feedback_cards.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/composer_tokens.dart';
import '../../../utils/skill_invocation.dart';
import '../../../models/skill_trigger_style.dart';
import '../../../utils/command_completion_matcher.dart';
import '../../../utils/file_mention_matcher.dart';
import '../../../utils/session_mentions.dart';
import '../../../utils/ordered_list_editing.dart';
import '../../../utils/platform_helper.dart';
import '../../../hooks/use_list_auto_complete.dart';
import '../../../hooks/use_voice_input.dart';
import '../../../models/messages.dart';
import '../../../providers/bridge_cubits.dart';
import '../../../services/bridge_service.dart';
import '../../../services/prompt_history_service.dart';
import '../../../utils/diff_parser.dart';
import '../../../widgets/chat_input_bar.dart';
import '../../../widgets/file_mention_overlay.dart';
import '../../../widgets/slash_command_overlay.dart';
import '../../settings/state/settings_cubit.dart';
import '../../../services/clipboard_image_service.dart';
import '../../../services/desktop_image_drop_service.dart';
import '../../../services/draft_service.dart';
import '../../../services/ios_clipboard_image_availability.dart';
import '../../../widgets/desktop_palette.dart';
import '../../prompt_history/prompt_history_recall.dart';
import '../../../utils/keyboard_shortcut_matchers.dart';
import '../../prompt_history/widgets/prompt_history_sheet.dart';
import '../../sketch/sketch_screen.dart';
import 'image_attachment_sheet.dart';
import 'ios_image_paste_button.dart';
import '../../../widgets/slash_command_sheet.dart'
    show
        SlashCommand,
        SlashCommandCategory,
        fallbackCodexSlashCommands,
        fallbackSlashCommands;
import '../state/chat_session_cubit.dart';
import 'queued_input_panel.dart';
import 'floating_composer_layout.dart';
import '../../../widgets/app_toast.dart';

enum _CompletionOverlay { slash, dollar, file }

/// Manages the chat input bar together with slash-command and @-mention
/// overlays using [OverlayPortal].
///
/// [inputController] is managed by the parent widget to preserve text across
/// rebuilds (e.g., when approval bar appears/disappears).
/// Overlay controllers and voice input are managed via hooks.
class ChatInputWithOverlays extends HookWidget {
  final String sessionId;
  final SessionWorkspaceInfo? workspace;
  final ProcessStatus status;
  final VoidCallback onGoToLatest;
  final TextEditingController inputController;

  /// Diff selection to attach (set by parent when returning from GitScreen).
  final DiffSelection? initialDiffSelection;

  /// Called after the diff selection is consumed into local state.
  final VoidCallback? onDiffSelectionConsumed;

  /// Called when the diff selection is cleared (sent or manually removed).
  final VoidCallback? onDiffSelectionCleared;

  /// Opens the diff screen with current selection state.
  final void Function(DiffSelection? currentSelection)? onOpenGitScreen;

  /// Custom hint text for the input field (e.g. provider-specific).
  final String? hintText;

  /// When true, composing remains available but sending is disabled.
  final bool inputBlocked;

  const ChatInputWithOverlays({
    super.key,
    required this.sessionId,
    this.workspace,
    required this.status,
    required this.onGoToLatest,
    required this.inputController,
    this.initialDiffSelection,
    this.onDiffSelectionConsumed,
    this.onDiffSelectionCleared,
    this.onOpenGitScreen,
    this.hintText,
    this.inputBlocked = false,
  });

  @override
  Widget build(BuildContext context) {
    // Track if input has text (initialize from controller's current value)
    final hasInputText = useState(inputController.text.trim().isNotEmpty);
    final isSending = useState(false);
    final feedbackCubit = context.read<DraftService>().mediaFeedback;
    useStream(feedbackCubit.stream, initialData: feedbackCubit.state);
    final feedbackEntries = feedbackCubit.items(sessionId);
    final feedbackBinding = MediaFeedbackBinding(feedbackCubit, sessionId);
    final githubSelection = context.read<DraftService>().githubSelection;
    useStream(githubSelection.stream, initialData: githubSelection.state);
    final githubItems = githubSelection.items(sessionId);

    // Track if input is completely empty (for slash command button swap)
    final isInputEmpty = useState(inputController.text.isEmpty);
    final isInMentionContext = useState(false);

    // List auto-complete (Google Keep-style)
    useListAutoComplete(inputController);

    // Voice input
    final voice = useVoiceInput(inputController);

    final settings = context.watch<SettingsCubit>().state;

    // Indent settings
    final indentSize = settings.indentSize;
    final canDedent = useState(false);

    // OverlayPortal controllers
    final slashPortalController = useMemoized(() => OverlayPortalController());
    final dollarPortalController = useMemoized(() => OverlayPortalController());
    final filePortalController = useMemoized(() => OverlayPortalController());

    // LayerLink for CompositedTransformFollower positioning
    final layerLink = useMemoized(() => LayerLink());

    // Filtered overlay items
    final filteredSlash = useState<List<SlashCommand>>(const []);
    final filteredDollar = useState<List<SlashCommand>>(const []);
    final filteredPlugins = useState<List<SlashCommand>>(const []);
    final filteredFiles = useState<List<String>>(const []);
    final activeCompletion = useState<_CompletionOverlay?>(null);
    final selectedCompletionIndex = useState(0);
    // Track text edits vs pure cursor/selection movement so clicking or
    // drag-selecting across existing `/skill`, `$skill`, or `@file` tokens does
    // not pop up completion overlays.
    final previousTextRef = useRef(inputController.text);
    final allowCompletionRef = useRef(false);
    // Set by the skill button so the `/` it inserts lists skills only.
    final skillOnlySlashRef = useRef(false);

    // Let a floating composer keep room for the completion options.
    final composerScope = FloatingComposerScope.maybeOf(context);
    final completionVisible = activeCompletion.value != null;
    useEffect(() {
      composerScope?.onCompletionVisibilityChanged(completionVisible);
      return null;
    }, [composerScope, completionVisible]);

    // Image attachment state (multiple images)
    final attachedImages = useState<List<({Uint8List bytes, String mimeType})>>(
      [],
    );
    final attachedSketchDocuments = useState<Map<int, String>>({});
    final activeSessionId = useRef(sessionId);
    activeSessionId.value = sessionId;
    final isSketchOpen = useRef(false);

    // Restore image draft on mount
    useEffect(() {
      final draftService = context.read<DraftService>();
      final imageDrafts = draftService.getImageDraft(sessionId);
      attachedImages.value = imageDrafts ?? [];
      attachedSketchDocuments.value = draftService.getSketchDocuments(
        sessionId,
      );
      return null;
    }, [sessionId]);

    // Diff selection attachment state
    final attachedDiffSelection = useState<DiffSelection?>(null);

    // Put a prompt retracted by the stop button back into the composer.
    final retractCubit = context.read<ChatSessionCubit>();
    final retractDrafts = context.read<DraftService>();
    useEffect(() {
      final sub = retractCubit.retractedInputs.listen((text) {
        if (text.isEmpty) return;
        final current = inputController.text;
        final restored = current.trim().isEmpty ? text : '$text\n$current';
        inputController.value = TextEditingValue(
          text: restored,
          selection: TextSelection.collapsed(offset: text.length),
        );
        retractDrafts.saveDraft(activeSessionId.value, restored);
      });
      return sub.cancel;
    }, [retractCubit]);

    // Prompt history: the sheet (button or shortcut) and ↑ / ↓ recall.
    final historySheetOpen = useRef(false);
    final composerFocusRequests = useMemoized(() => ValueNotifier<int>(0));
    useEffect(() => composerFocusRequests.dispose, [composerFocusRequests]);
    final showPromptHistoryRef = useRef<VoidCallback?>(null);
    useEffect(() {
      final sub = retractCubit.promptHistoryRequests.listen((_) {
        if (context.mounted) showPromptHistoryRef.value?.call();
      });
      return sub.cancel;
    }, [retractCubit]);
    final historyProjectPath = context.select<ChatSessionCubit, String?>(
      (cubit) => cubit.state.projectPath,
    );
    final historyProjectId = workspace?.projectId;
    final historyRecall = useMemoized(
      () => PromptHistoryRecall(
        loadEntries: () async {
          final hasProject =
              historyProjectPath?.trim().isNotEmpty == true ||
              historyProjectId?.trim().isNotEmpty == true;
          if (!context.mounted) return const <String>[];
          // Read on use: the service is only needed once a key asks for it.
          final entries = await context.read<PromptHistoryService>().getPrompts(
            sort: PromptSortOrder.recency,
            filters: PromptHistoryFilters(currentProjectOnly: hasProject),
            currentProjectPath: historyProjectPath,
            currentProjectId: historyProjectId,
            limit: 200,
          );
          return [for (final entry in entries) entry.text];
        },
      ),
      [sessionId, historyProjectPath, historyProjectId],
    );

    // Consume initialDiffSelection from parent
    useEffect(() {
      if (initialDiffSelection != null && !initialDiffSelection!.isEmpty) {
        attachedDiffSelection.value = initialDiffSelection;
        onDiffSelectionConsumed?.call();
      }
      return null;
    }, [initialDiffSelection]);

    // Project files for @-mention
    final projectFiles = context.watch<FileListCubit>().state;

    // Slash commands from cubit
    final chatCubit = context.read<ChatSessionCubit>();
    final isCodex = chatCubit.isCodex;
    final isAntigravity = chatCubit.isAntigravity;
    // Steer/queue choice is only meaningful while a turn is running and the
    // Bridge understands per-message delivery. Antigravity steers by itself.
    final busyDelivery =
        chatCubit.supportsInputDeliveryChoice && status != ProcessStatus.idle
        ? settings.defaultInputDelivery
        : null;
    final completionItems = context
        .watch<ChatSessionCubit>()
        .state
        .slashCommands;
    final sessionSlashCommands = completionItems
        .where((c) => c.command.startsWith('/'))
        .toList();
    // Antigravity reports its own commands; the Claude built-ins do not apply.
    final fallbackCommands = isCodex
        ? fallbackCodexSlashCommands
        : isAntigravity
        ? const <SlashCommand>[]
        : fallbackSlashCommands;
    final commands = [
      ...fallbackCommands,
      ...sessionSlashCommands.where(
        (item) => !fallbackCommands.any(
          (fallback) => fallback.command == item.command,
        ),
      ),
    ];
    final provider = chatCubit.effectiveProvider;
    final skillTriggerStyle = settings.skillTriggerStyle;
    // Codex always needs `$` for apps; Claude only when skills may be typed
    // with `$` (converted back to `/` on send). Antigravity has no `$` form.
    final dollarEnabled =
        isCodex ||
        (!isAntigravity && skillTriggerStyle != SkillTriggerStyle.slash);
    final dollarEntities = isCodex
        ? completionItems.where((c) => c.command.startsWith(r'$')).toList()
        : dollarEnabled
        ? [
            for (final command in commands)
              if (isClaudeSkillCommand(command)) _dollarAlias(command),
          ]
        : const <SlashCommand>[];
    final skillTokens = dollarEntities
        .where((c) => c.category == SlashCommandCategory.skill)
        .map((c) => c.command)
        .toSet();
    final appTokens = dollarEntities
        .where((c) => c.category == SlashCommandCategory.app)
        .map((c) => c.command)
        .toSet();
    final pluginEntities = completionItems
        .where((c) => c.category == SlashCommandCategory.plugin)
        .toList();
    final pluginTokens = pluginEntities.map((c) => c.command).toSet();
    // Other sessions of this project, when the Bridge lets agents message
    // each other. Shown above plugins and files after `@`.
    // Rebuilt only when the set of names changes: the session list is
    // broadcast on every message of every session.
    final sessionMentionsKey = chatCubit.supportsSessionMessaging
        ? context.select<ActiveSessionsCubit?, String>(
            (cubit) => sessionMentionCandidates(
              sessions: cubit?.state ?? const <SessionInfo>[],
              currentSessionId: sessionId,
            ).map((c) => c.command).join('\u0001'),
          )
        : '';
    final sessionMentions = sessionMentionsKey.isEmpty
        ? const <SlashCommand>[]
        : sessionMentionCandidates(
            sessions:
                context.read<ActiveSessionsCubit?>()?.state ??
                const <SessionInfo>[],
            currentSessionId: sessionId,
          );
    final composerTokenConfig = ComposerTokenConfig(
      provider: provider,
      dollarTrigger: dollarEnabled,
      slashCommands: commands.map((c) => c.command).toSet(),
      skillTokens: skillTokens,
      appTokens: appTokens,
      pluginTokens: pluginTokens,
      fileMentions: projectFiles.toSet(),
      sessionMentions: sessionMentions.map((c) => c.command).toSet(),
    );
    final composerTokenPalette = ComposerTokenPalette.fromTheme(
      Theme.of(context),
    );

    if (inputController case final ComposerTextEditingController controller) {
      controller.updateTokenState(
        config: composerTokenConfig,
        palette: composerTokenPalette,
      );
    }

    void showCompletion(
      _CompletionOverlay overlay,
      int itemCount,
      OverlayPortalController controller,
    ) {
      if (itemCount <= 0) {
        _setPortalVisibility(controller, visible: false);
        if (activeCompletion.value == overlay) {
          activeCompletion.value = null;
          selectedCompletionIndex.value = 0;
        }
        return;
      }
      activeCompletion.value = overlay;
      selectedCompletionIndex.value = 0;
      _setPortalVisibility(controller, visible: true);
    }

    void hideCompletion(
      _CompletionOverlay overlay,
      OverlayPortalController controller,
    ) {
      _setPortalVisibility(controller, visible: false);
      if (activeCompletion.value == overlay) {
        activeCompletion.value = null;
        selectedCompletionIndex.value = 0;
      }
    }

    void hideAllCompletions() {
      allowCompletionRef.value = false;
      _setPortalVisibility(slashPortalController, visible: false);
      _setPortalVisibility(dollarPortalController, visible: false);
      _setPortalVisibility(filePortalController, visible: false);
      activeCompletion.value = null;
      selectedCompletionIndex.value = 0;
    }

    // Input change listener
    useEffect(
      () {
        var effectActive = true;

        void onChange() {
          final text = inputController.text;
          final selection = inputController.selection;
          final textChanged = text != previousTextRef.value;
          previousTextRef.value = text;

          final trimHasText = text.trim().isNotEmpty;
          if (trimHasText != hasInputText.value) {
            hasInputText.value = trimHasText;
          }
          final empty = text.isEmpty;
          if (empty != isInputEmpty.value) {
            isInputEmpty.value = empty;
          }
          // Sending clears the text without a selection, which returns early
          // below; drop the skill button's filter here so it cannot linger.
          if (empty) skillOnlySlashRef.value = false;

          // Never keep or open completions while the user has a range
          // selection (e.g. partial copy/paste across `/skill` or `@file`).
          if (!selection.isValid || !selection.isCollapsed) {
            if (isInMentionContext.value) {
              isInMentionContext.value = false;
            }
            hideAllCompletions();
            return;
          }

          final cursorPos = selection.baseOffset;
          final slashQuery = _extractTriggerQuery(
            text,
            cursorPos,
            trigger: '/',
          );
          // The skill button's filter lasts until its `/` query closes.
          if (slashQuery == null) skillOnlySlashRef.value = false;
          final dollarQuery = slashQuery == null && dollarEnabled
              ? _extractTriggerQuery(text, cursorPos, trigger: r'$')
              : null;
          final mentionQuery = slashQuery == null && dollarQuery == null
              ? _extractMentionQuery(text, cursorPos)
              : null;

          // Keep @-mention button state accurate even during cursor movement.
          final inMention = mentionQuery != null;
          if (inMention != isInMentionContext.value) {
            isInMentionContext.value = inMention;
          }

          if (textChanged) {
            allowCompletionRef.value =
                slashQuery != null ||
                dollarQuery != null ||
                mentionQuery != null;
          } else if (!allowCompletionRef.value &&
              activeCompletion.value == null) {
            return;
          }

          if (slashQuery != null) {
            final query = '/${slashQuery.toLowerCase()}';
            // Before the session reports its skills, keep the full list so
            // the button still opens something.
            final skillCommands = skillOnlySlashRef.value
                ? commands.where(isClaudeSkillCommand).toList()
                : const <SlashCommand>[];
            final filtered = rankCommandCompletions(
              skillCommands.isEmpty ? commands : skillCommands,
              query,
              (command) => command.command,
            );
            if (filtered.isNotEmpty) {
              filteredSlash.value = filtered;
              showCompletion(
                _CompletionOverlay.slash,
                filtered.length,
                slashPortalController,
              );
            } else {
              hideCompletion(_CompletionOverlay.slash, slashPortalController);
            }
            hideCompletion(_CompletionOverlay.dollar, dollarPortalController);
            hideCompletion(_CompletionOverlay.file, filePortalController);
          } else if (dollarQuery != null) {
            hideCompletion(_CompletionOverlay.slash, slashPortalController);
            final q = '${r'$'}${dollarQuery.toLowerCase()}';
            final filtered = rankCommandCompletions(
              dollarEntities,
              q,
              (command) => command.command,
            );
            if (filtered.isNotEmpty) {
              filteredDollar.value = filtered;
              showCompletion(
                _CompletionOverlay.dollar,
                filtered.length,
                dollarPortalController,
              );
            } else {
              hideCompletion(_CompletionOverlay.dollar, dollarPortalController);
            }
            hideCompletion(_CompletionOverlay.file, filePortalController);
          } else if (mentionQuery != null &&
              (projectFiles.isNotEmpty ||
                  pluginEntities.isNotEmpty ||
                  sessionMentions.isNotEmpty)) {
            hideCompletion(_CompletionOverlay.slash, slashPortalController);
            hideCompletion(_CompletionOverlay.dollar, dollarPortalController);
            final q = mentionQuery.toLowerCase();
            final filteredPluginItems = [
              ...filterSessionMentions(sessionMentions, q),
              ...rankCommandCompletions(
                pluginEntities,
                '@$q',
                (command) => command.command,
              ),
            ];
            final scored =
                projectFiles
                    .map((f) => (file: f, score: scoreFileMentionPath(f, q)))
                    .where((e) => e.score >= 0)
                    .toList()
                  ..sort((a, b) {
                    final cmp = a.score.compareTo(b.score);
                    return cmp != 0
                        ? cmp
                        : a.file.length.compareTo(b.file.length);
                  });
            final filtered = scored.take(15).map((e) => e.file).toList();
            if (filteredPluginItems.isNotEmpty || filtered.isNotEmpty) {
              filteredPlugins.value = filteredPluginItems;
              filteredFiles.value = filtered;
              showCompletion(
                _CompletionOverlay.file,
                filteredPluginItems.length + filtered.length,
                filePortalController,
              );
            } else {
              filteredPlugins.value = const [];
              hideCompletion(_CompletionOverlay.file, filePortalController);
            }
          } else {
            filteredPlugins.value = const [];
            hideAllCompletions();
          }
        }

        inputController.addListener(onChange);
        SchedulerBinding.instance.addPostFrameCallback((_) {
          if (effectActive && context.mounted) onChange();
        });
        return () {
          effectActive = false;
          inputController.removeListener(onChange);
        };
      },
      [
        completionItems,
        isCodex,
        dollarEnabled,
        projectFiles,
        inputController,
        sessionMentionsKey,
      ],
    );

    // Update canDedent on cursor/text changes
    useEffect(() {
      void onCursorChange() {
        canDedent.value = _currentLineHasLeadingSpaces(inputController);
      }

      inputController.addListener(onCursorChange);
      return () => inputController.removeListener(onCursorChange);
    }, [inputController]);

    void indent() {
      final spaces = ' ' * indentSize;
      _applyIndent(inputController, spaces, isIndent: true);
      canDedent.value = _currentLineHasLeadingSpaces(inputController);
    }

    void dedent() {
      final spaces = ' ' * indentSize;
      _applyIndent(inputController, spaces, isIndent: false);
      canDedent.value = _currentLineHasLeadingSpaces(inputController);
    }

    void insertSlashPrefix() {
      inputController.text = '/';
      inputController.selection = TextSelection.fromPosition(
        const TextPosition(offset: 1),
      );
    }

    void insertMention() {
      _insertTrigger(inputController, '@');
    }

    // Codex completes skills and apps with `$`. Claude follows the trigger
    // chosen in settings, and Antigravity only has `/`.
    final skillButton = isCodex
        ? const ComposerSkillButton(
            trigger: r'$',
            target: ComposerSkillButtonTarget.skillOrApp,
          )
        : isAntigravity
        ? const ComposerSkillButton(
            trigger: '/',
            target: ComposerSkillButtonTarget.commandOrSkill,
          )
        : ComposerSkillButton(
            trigger: composerSkillTrigger(provider, skillTriggerStyle),
            target: ComposerSkillButtonTarget.skill,
          );

    void insertSkillTrigger() {
      // Antigravity reports commands and skills as one untyped list.
      skillOnlySlashRef.value = skillButton.trigger == '/' && !isAntigravity;
      _insertTrigger(inputController, skillButton.trigger);
    }

    // Callbacks
    /// Skills are inserted with the trigger the user chose in settings; the
    /// cubit converts them to the agent's native form when sending.
    String? skillInsertText(SlashCommand command) {
      // Antigravity commands are inserted exactly as reported.
      if (isAntigravity) return null;
      final isSkill = isCodex
          ? command.skillInfo != null
          : command.command.startsWith(r'$') || isClaudeSkillCommand(command);
      if (!isSkill) return null;
      final name = command.command.substring(1);
      return '${composerSkillTrigger(provider, skillTriggerStyle)}$name ';
    }

    void onSlashCommandSelected(SlashCommand command) {
      hideCompletion(_CompletionOverlay.slash, slashPortalController);
      _replaceActiveTriggerQuery(
        inputController,
        trigger: '/',
        replacement: skillInsertText(command) ?? command.insertText,
      );
    }

    void onDollarEntitySelected(SlashCommand command) {
      hideCompletion(_CompletionOverlay.dollar, dollarPortalController);
      _replaceActiveTriggerQuery(
        inputController,
        trigger: r'$',
        replacement: skillInsertText(command) ?? '${command.command} ',
      );
    }

    void onPluginMentionSelected(SlashCommand command) {
      hideCompletion(_CompletionOverlay.file, filePortalController);
      _replaceActiveTriggerQuery(
        inputController,
        trigger: '@',
        replacement: '${command.command} ',
      );
    }

    void onFileMentionSelected(String filePath) {
      hideCompletion(_CompletionOverlay.file, filePortalController);
      final text = inputController.text;
      final cursorPos = inputController.selection.baseOffset;
      final beforeCursor = text.substring(0, cursorPos);
      final atIndex = beforeCursor.lastIndexOf('@');
      if (atIndex < 0) return;
      final afterCursor = text.substring(cursorPos);
      final newText = '${text.substring(0, atIndex)}@$filePath $afterCursor';
      inputController.text = newText;
      final newCursor = atIndex + 1 + filePath.length + 1;
      inputController.selection = TextSelection.fromPosition(
        TextPosition(offset: newCursor),
      );
    }

    int activeCompletionCount() {
      return switch (activeCompletion.value) {
        _CompletionOverlay.slash => filteredSlash.value.length,
        _CompletionOverlay.dollar => filteredDollar.value.length,
        _CompletionOverlay.file =>
          filteredPlugins.value.length + filteredFiles.value.length,
        null => 0,
      };
    }

    int boundedCompletionIndex(int count) {
      if (count <= 0) return 0;
      return selectedCompletionIndex.value.clamp(0, count - 1).toInt();
    }

    void moveCompletionSelection(int delta) {
      final count = activeCompletionCount();
      if (count <= 0) return;
      final current = boundedCompletionIndex(count);
      selectedCompletionIndex.value = (current + delta + count) % count;
    }

    void moveCompletionSelectionToStart() {
      if (activeCompletionCount() <= 0) return;
      selectedCompletionIndex.value = 0;
    }

    void moveCompletionSelectionToEnd() {
      final count = activeCompletionCount();
      if (count <= 0) return;
      selectedCompletionIndex.value = count - 1;
    }

    bool selectActiveCompletion() {
      final active = activeCompletion.value;
      if (active == null) return false;
      final count = activeCompletionCount();
      if (count <= 0) {
        hideAllCompletions();
        return false;
      }
      final index = boundedCompletionIndex(count);
      switch (active) {
        case _CompletionOverlay.slash:
          onSlashCommandSelected(filteredSlash.value[index]);
        case _CompletionOverlay.dollar:
          onDollarEntitySelected(filteredDollar.value[index]);
        case _CompletionOverlay.file:
          final pluginCount = filteredPlugins.value.length;
          if (index < pluginCount) {
            onPluginMentionSelected(filteredPlugins.value[index]);
          } else {
            onFileMentionSelected(filteredFiles.value[index - pluginCount]);
          }
      }
      return true;
    }

    KeyEventResult handleCompletionKeyEvent(KeyEvent event) {
      if (activeCompletion.value == null) return KeyEventResult.ignored;
      if (!inputController.selection.isValid ||
          !inputController.selection.isCollapsed) {
        hideAllCompletions();
        return KeyEventResult.ignored;
      }
      final key = event.logicalKey;
      final hardware = HardwareKeyboard.instance;
      if (_isCompletionNextShortcut(event)) {
        moveCompletionSelection(1);
        return KeyEventResult.handled;
      }
      if (_isCompletionPreviousShortcut(event)) {
        moveCompletionSelection(-1);
        return KeyEventResult.handled;
      }
      if (_isCompletionStartShortcut(event)) {
        moveCompletionSelectionToStart();
        return KeyEventResult.handled;
      }
      if (_isCompletionEndShortcut(event)) {
        moveCompletionSelectionToEnd();
        return KeyEventResult.handled;
      }
      final hasArrowModifier =
          hardware.isShiftPressed ||
          hardware.isMetaPressed ||
          hardware.isAltPressed ||
          hardware.isControlPressed;
      if (!hasArrowModifier && key == LogicalKeyboardKey.arrowDown) {
        moveCompletionSelection(1);
        return KeyEventResult.handled;
      }
      if (!hasArrowModifier && key == LogicalKeyboardKey.arrowUp) {
        moveCompletionSelection(-1);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.tab ||
          (key == LogicalKeyboardKey.enter && !hardware.isShiftPressed)) {
        selectActiveCompletion();
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.escape) {
        hideAllCompletions();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    void saveAttachments() {
      context.read<DraftService>().saveImageDraft(
        sessionId,
        attachedImages.value,
        sketchDocuments: attachedSketchDocuments.value,
      );
    }

    /// Add image bytes using the same limit and persistence for every source.
    void addImageBytes(
      Uint8List bytes,
      String mimeType, {
      String? sketchDocument,
    }) {
      if (!context.mounted || activeSessionId.value != sessionId) return;
      const maxImages = 5;
      if (attachedImages.value.length >= maxImages) return;
      final index = attachedImages.value.length;
      final updated = [
        ...attachedImages.value,
        (bytes: bytes, mimeType: mimeType),
      ];
      attachedImages.value = updated;
      if (sketchDocument != null) {
        attachedSketchDocuments.value = {
          ...attachedSketchDocuments.value,
          index: sketchDocument,
        };
      }
      saveAttachments();
    }

    Future<void> openSketch({int? imageIndex}) async {
      if (isSketchOpen.value || activeSessionId.value != sessionId) return;
      if (imageIndex != null &&
          (imageIndex < 0 || imageIndex >= attachedImages.value.length)) {
        return;
      }
      const maxImages = 5;
      void showImageLimit() =>
          AppToast.of(context)
              .show(AppLocalizations.of(context).imageLimitReached(maxImages));
      if (imageIndex == null && attachedImages.value.length >= maxImages) {
        showImageLimit();
        return;
      }
      final original = imageIndex == null
          ? null
          : attachedImages.value[imageIndex];
      final document = attachedSketchDocuments.value[imageIndex];
      isSketchOpen.value = true;
      hideAllCompletions();
      FocusManager.instance.primaryFocus?.unfocus();
      try {
        final result = await Navigator.of(context).push<SketchResult>(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => SketchScreen(
              initialDocumentJson: document,
              backgroundImageBytes: document == null ? original?.bytes : null,
            ),
          ),
        );
        if (result == null ||
            !context.mounted ||
            activeSessionId.value != sessionId) {
          return;
        }
        if (original == null) {
          if (attachedImages.value.length >= maxImages) {
            showImageLimit();
            return;
          }
          addImageBytes(
            result.bytes,
            'image/png',
            sketchDocument: result.documentJson,
          );
        } else {
          // A pending paste/removal may have shifted the attachment's index.
          final index = attachedImages.value.indexWhere(
            (image) => identical(image.bytes, original.bytes),
          );
          if (index < 0) return;
          final updated = [...attachedImages.value];
          updated[index] = (bytes: result.bytes, mimeType: 'image/png');
          attachedImages.value = updated;
          attachedSketchDocuments.value = {
            ...attachedSketchDocuments.value,
            index: result.documentJson,
          };
          saveAttachments();
        }
      } finally {
        isSketchOpen.value = false;
      }
    }

    /// Handle images dropped via OS drag-and-drop (desktop).
    void handleDroppedImages(List<ClipboardImageData> images) {
      for (final image in images) {
        addImageBytes(image.bytes, image.mimeType);
      }
    }

    Future<void> sendMessage({InputDelivery? delivery}) async {
      if (inputBlocked || isSending.value) return;
      final inputSnapshot = inputController.text;
      final text = inputSnapshot.trim();
      if (text.isEmpty &&
          attachedImages.value.isEmpty &&
          attachedDiffSelection.value == null &&
          feedbackEntries.isEmpty &&
          githubItems.isEmpty) {
        return;
      }
      HapticFeedback.lightImpact();
      isSending.value = true;

      final cubit = context.read<ChatSessionCubit>();
      final draftService = context.read<DraftService>();
      final images = List.of(attachedImages.value);
      final imageDraftRevision = draftService.imageDraftRevision(sessionId);
      final selection = attachedDiffSelection.value;

      // Build final message text with the requested diff prepended.
      final feedbackSnapshot = List<MediaFeedback>.of(feedbackEntries);
      // A command the app handles itself (Codex `/goal ...`) is passed through
      // as typed; the selection stays for the next real message.
      final githubSnapshot =
          cubit.handlesLocally(text, hasImages: images.isNotEmpty)
          ? const <GitHubSelectedItem>[]
          : List<GitHubSelectedItem>.of(githubItems);
      // The URLs follow the user's text, so a skill trigger typed first stays
      // ahead of them. An attached diff is still prepended before the text
      // below, as it was before selections existed.
      var finalText = appendGitHubSelection(text, githubSnapshot);
      if (selection != null) {
        if (selection.diffText.isNotEmpty) {
          final prefix = '```diff\n${selection.diffText}\n```';
          finalText = finalText.isEmpty ? prefix : '$prefix\n\n$finalText';
        }
      }

      try {
        final ({List<FeedbackImage> images, Map<String, int> indices}) prepared;
        final bridge = context.read<BridgeService>();
        if (feedbackSnapshot.any((entry) {
          final media = entry.media;
          final latest = media.projectPath == null || media.path == null
              ? null
              : bridge.fileModificationTimesForProject(
                  media.projectPath!,
                )[media.path];
          return media.modifiedAt != null &&
              latest != null &&
              media.modifiedAt != latest;
        })) {
          AppToast.of(context)
              .show(AppLocalizations.of(context).mediaFeedbackSourceChanged);
          return;
        }
        try {
          prepared = await feedbackImages(feedbackSnapshot, images);
        } catch (_) {
          if (context.mounted) {
            AppToast.of(context)
                .show(AppLocalizations.of(context).mediaFeedbackSendError);
          }
          return;
        }
        // A preview may finish loading after the originating session was closed.
        if (!context.mounted || activeSessionId.value != sessionId) return;
        finalText = appendMediaFeedback(
          finalText,
          feedbackSnapshot,
          attachmentIndices: prepared.indices,
        );
        final messageToSend = finalText.isEmpty
            ? 'What is in this image?'
            : finalText;
        final accepted = await cubit.sendMessage(
          messageToSend,
          images: prepared.images.isEmpty ? null : prepared.images,
          mentionablePaths: projectFiles,
          delivery: delivery ?? busyDelivery,
        );
        if (!accepted) return;
        feedbackCubit.removeSent(sessionId, feedbackSnapshot);
        githubSelection.removeSent(sessionId, githubSnapshot);
        if (!context.mounted) {
          if (draftService.getDraft(sessionId) == inputSnapshot) {
            draftService.deleteDraft(sessionId);
          }
          draftService.removeSentImagesFromDraft(
            sessionId,
            images,
            expectedRevision: imageDraftRevision,
          );
          return;
        }

        if (inputController.text == inputSnapshot) {
          inputController.clear();
          draftService.deleteDraft(sessionId);
        }

        if (images.isNotEmpty) {
          final currentImages = attachedImages.value;
          final currentSketchDocuments = attachedSketchDocuments.value;
          final remainingImages = <({Uint8List bytes, String mimeType})>[];
          final remainingSketchDocuments = <int, String>{};
          for (var index = 0; index < currentImages.length; index++) {
            final image = currentImages[index];
            if (images.any((sent) => identical(sent.bytes, image.bytes))) {
              continue;
            }
            final nextIndex = remainingImages.length;
            remainingImages.add(image);
            final sketchDocument = currentSketchDocuments[index];
            if (sketchDocument != null) {
              remainingSketchDocuments[nextIndex] = sketchDocument;
            }
          }
          attachedImages.value = remainingImages;
          attachedSketchDocuments.value = remainingSketchDocuments;
          saveAttachments();
        }

        if (selection != null &&
            identical(attachedDiffSelection.value, selection)) {
          attachedDiffSelection.value = null;
          onDiffSelectionCleared?.call();
        }

        onGoToLatest();

        // Record prompt in history (skip auto-generated fallback text)
        if (finalText.isNotEmpty) {
          final projectPath = cubit.state.projectPath ?? '';
          context.read<PromptHistoryService>().recordPrompt(
            finalText,
            projectPath: projectPath,
            workspace: workspace,
            bridgeService: context.read<BridgeService>(),
            sessionId: sessionId,
          );
        }
      } finally {
        if (context.mounted) isSending.value = false;
      }
    }

    Future<void> pickImageFromGallery() async {
      const maxImages = 5;
      final currentCount = attachedImages.value.length;
      final remaining = maxImages - currentCount;

      if (remaining <= 0) {
        if (context.mounted) {
          AppToast.of(context)
              .show(AppLocalizations.of(context).imageLimitReached(maxImages));
        }
        return;
      }

      final picker = ImagePicker();
      final List<XFile> picked = await picker.pickMultiImage(
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 85,
      );

      if (picked.isEmpty) return;

      // Truncate to remaining slots
      final truncated = picked.length > remaining;
      final filesToAdd = picked.take(remaining).toList();

      final newImages = <({Uint8List bytes, String mimeType})>[];
      for (final file in filesToAdd) {
        final bytes = await file.readAsBytes();
        if (!context.mounted) return;
        final mimeType = _detectMimeType(bytes, file.path);
        newImages.add((bytes: bytes, mimeType: mimeType));
      }

      final updated = [...attachedImages.value, ...newImages];
      attachedImages.value = updated;

      // Persist image draft
      if (context.mounted) {
        saveAttachments();

        if (truncated) {
          AppToast.of(context).show(
            AppLocalizations.of(
              context,
            ).imageLimitTruncated(maxImages, picked.length - filesToAdd.length),
          );
        }
      }
    }

    void addNativePastedImage(Uint8List bytes, String mimeType) {
      if (!context.mounted || activeSessionId.value != sessionId) return;
      if (attachedImages.value.length >= 5) {
        AppToast.of(context)
            .show(AppLocalizations.of(context).imageLimitReached(5));
        return;
      }
      addImageBytes(bytes, mimeType);
    }

    Future<void> pasteFromClipboard({bool useLegacyIOS = false}) async {
      const maxImages = 5;
      if (attachedImages.value.length >= maxImages) {
        if (context.mounted) {
          AppToast.of(context)
              .show(AppLocalizations.of(context).imageLimitReached(maxImages));
        }
        return;
      }

      if (isIOSPlatform && !useLegacyIOS) {
        await showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          builder: (sheetContext) => IOSImagePasteSheet(
            onImage: (bytes, mimeType) {
              Navigator.pop(sheetContext);
              addNativePastedImage(bytes, mimeType);
            },
            onLegacyPaste: () {
              Navigator.pop(sheetContext);
              pasteFromClipboard(useLegacyIOS: true);
            },
          ),
        );
        return;
      }

      final clipboard = ClipboardImageService.instance;
      if (!clipboard.isAvailable) {
        if (context.mounted) {
          AppToast.of(context)
              .show(AppLocalizations.of(context).clipboardNotAvailable);
        }
        return;
      }

      try {
        final image = await clipboard.readImage();
        if (image != null) {
          if (context.mounted) {
            addImageBytes(image.bytes, image.mimeType);
          }
          return;
        }

        // No image found in clipboard
        if (context.mounted) {
          AppToast.of(context)
              .show(AppLocalizations.of(context).noImageInClipboard);
        }
      } on PlatformException catch (e) {
        if (context.mounted) {
          final message = e.code == 'image_load_failed'
              ? AppLocalizations.of(context).failedToLoadImage
              : AppLocalizations.of(context).failedToReadClipboard;
          AppToast.of(context).show(message);
        }
      } catch (_) {
        if (context.mounted) {
          AppToast.of(context)
              .show(AppLocalizations.of(context).failedToReadClipboard);
        }
      }
    }

    /// Try to paste an image from clipboard. Returns true if an image was
    /// found, false if only text (or nothing) is in the clipboard.
    /// Used by Cmd+V handler to decide whether to fall back to text paste.
    Future<bool> tryPasteImage() async {
      const maxImages = 5;
      if (attachedImages.value.length >= maxImages) return false;
      final clipboard = ClipboardImageService.instance;
      if (!clipboard.isAvailable) return false;
      try {
        final image = await clipboard.readImage();
        if (!context.mounted) return false;
        if (image != null) {
          addImageBytes(image.bytes, image.mimeType);
          return true;
        }
        return false;
      } catch (e) {
        // Fall back to a text paste: apps such as spreadsheets put text next
        // to an image form that may be too large or unreadable.
        debugPrint('[paste] Failed to read clipboard: $e');
        return false;
      }
    }

    Future<bool> hasClipboardImage() {
      return ClipboardImageService.instance.hasImage();
    }

    Future<bool> hasContextMenuClipboardImage() {
      if (isIOSPlatform) {
        return IOSClipboardImageAvailability.hasSupportedImage();
      }
      return hasClipboardImage();
    }

    Future<void> showAttachOptions() async {
      await showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (sheetContext) => ImageAttachmentSheet(
          clipboardHasImage: hasContextMenuClipboardImage(),
          onNativeImage: isIOSPlatform
              ? (bytes, mimeType) {
                  Navigator.pop(sheetContext);
                  addNativePastedImage(bytes, mimeType);
                }
              : null,
          onGallery: () {
            Navigator.pop(sheetContext);
            pickImageFromGallery();
          },
          onClipboard: () {
            Navigator.pop(sheetContext);
            pasteFromClipboard();
          },
          onSketch: () {
            Navigator.pop(sheetContext);
            openSketch();
          },
        ),
      );
    }

    void clearAttachment([int? index]) {
      if (index != null && index >= 0 && index < attachedImages.value.length) {
        attachedImages.value = [...attachedImages.value]..removeAt(index);
        attachedSketchDocuments.value = {
          for (final entry in attachedSketchDocuments.value.entries)
            if (entry.key != index)
              (entry.key > index ? entry.key - 1 : entry.key): entry.value,
        };
      } else {
        attachedImages.value = [];
        attachedSketchDocuments.value = {};
      }
      saveAttachments();
    }

    void clearDiffSelection() {
      attachedDiffSelection.value = null;
      onDiffSelectionCleared?.call();
    }

    void stopSession() {
      HapticFeedback.mediumImpact();
      context.read<ChatSessionCubit>().stop();
    }

    void interruptSession() {
      HapticFeedback.mediumImpact();
      // Like Claude Code's Esc: with an empty composer, an interrupted prompt
      // the agent has not answered yet comes back here for editing.
      final composerEmpty =
          inputController.text.trim().isEmpty &&
          attachedImages.value.isEmpty &&
          attachedDiffSelection.value == null;
      context.read<ChatSessionCubit>().interrupt(retract: composerEmpty);
    }

    void showPromptHistory() {
      // The shortcut toggles: a second press closes the open sheet.
      if (historySheetOpen.value) {
        Navigator.of(context).maybePop();
        return;
      }
      final service = context.read<PromptHistoryService>();
      final bridge = context.read<BridgeService>();
      final projectPath = context.read<ChatSessionCubit>().state.projectPath;
      historySheetOpen.value = true;
      Widget history({required bool palette}) => PromptHistorySheet(
        service: service,
        bridgeService: bridge,
        palette: palette,
        currentProjectPath: projectPath,
        currentProjectId: workspace?.projectId,
        currentBridgeId:
            bridge.promptHistoryBridgeId ??
            service.bridgeIdForUrl(bridge.lastUrl),
        onSelect: (text) {
          inputController.value = TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: text.length),
          );
          // On desktop the prompt is ready to edit or send: focus the field,
          // caret at the end. Elsewhere that would raise the keyboard.
          if (!isDesktopPlatform) return;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) composerFocusRequests.value++;
          });
        },
      );
      // Desktop: a floating palette driven from the keyboard. Elsewhere: a
      // bottom sheet within thumb reach.
      final closed = isDesktopPlatform
          ? showDesktopPalette<void>(
              context: context,
              builder: (_) => history(palette: true),
            )
          : showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              constraints: const BoxConstraints(),
              builder: (_) =>
                  _PromptHistorySheetFrame(child: history(palette: false)),
            );
      closed.whenComplete(() => historySheetOpen.value = false);
    }

    showPromptHistoryRef.value = showPromptHistory;

    // ↑ / Ctrl+P in an empty composer steps back through this project's
    // prompts; ↓ / Ctrl+N steps forward again.
    KeyEventResult handleHistoryRecallKeyEvent(KeyEvent event) {
      final older = isPreviousItemKey(event);
      if (!older && !isNextItemKey(event)) return KeyEventResult.ignored;
      final text = inputController.text;
      if (!historyRecall.canStep(text, older: older) ||
          !inputController.selection.isCollapsed) {
        return KeyEventResult.ignored;
      }
      unawaited(() async {
        final next = await historyRecall.step(text, older: older);
        if (next == null || !context.mounted) return;
        if (inputController.text != text) return;
        inputController.value = TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: next.length),
        );
        // A recalled `/command` or `@file` must not open its completion list:
        // the list would take the next arrow key and Enter.
        hideAllCompletions();
      }());
      return KeyEventResult.handled;
    }

    final screenWidth = MediaQuery.sizeOf(context).width;

    return LayoutBuilder(
      builder: (context, constraints) {
        final composerWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : screenWidth;
        final overlayWidth = (composerWidth - 16).clamp(0.0, screenWidth);

        Widget buildFollowerOverlay({required Widget child}) {
          return CompositedTransformFollower(
            link: layerLink,
            targetAnchor: Alignment.topLeft,
            followerAnchor: Alignment.bottomLeft,
            offset: const Offset(8, 0),
            child: SizedBox(
              width: overlayWidth,
              child: TextFieldTapRegion(child: child),
            ),
          );
        }

        return OverlayPortal(
          controller: slashPortalController,
          overlayChildBuilder: (_) => Positioned(
            left: 0,
            top: 0,
            child: buildFollowerOverlay(
              child: SlashCommandOverlay(
                filteredCommands: filteredSlash.value,
                selectedIndex: selectedCompletionIndex.value,
                onSelect: onSlashCommandSelected,
                onDismiss: () => hideCompletion(
                  _CompletionOverlay.slash,
                  slashPortalController,
                ),
              ),
            ),
          ),
          child: OverlayPortal(
            controller: dollarPortalController,
            overlayChildBuilder: (_) => Positioned(
              left: 0,
              top: 0,
              child: buildFollowerOverlay(
                child: SlashCommandOverlay(
                  filteredCommands: filteredDollar.value,
                  selectedIndex: selectedCompletionIndex.value,
                  onSelect: onDollarEntitySelected,
                  onDismiss: () => hideCompletion(
                    _CompletionOverlay.dollar,
                    dollarPortalController,
                  ),
                ),
              ),
            ),
            child: OverlayPortal(
              controller: filePortalController,
              overlayChildBuilder: (_) => Positioned(
                left: 0,
                top: 0,
                child: buildFollowerOverlay(
                  child: FileMentionOverlay(
                    filteredPlugins: filteredPlugins.value,
                    filteredFiles: filteredFiles.value,
                    selectedIndex: selectedCompletionIndex.value,
                    onSelectPlugin: onPluginMentionSelected,
                    onSelect: onFileMentionSelected,
                    onDismiss: () => hideCompletion(
                      _CompletionOverlay.file,
                      filePortalController,
                    ),
                  ),
                ),
              ),
              child: CompositedTransformTarget(
                link: layerLink,
                child: DesktopImageDropTarget(
                  enabled: isDesktopPlatform,
                  onImagesDropped: handleDroppedImages,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GitHubSelectionCards(
                        cubit: githubSelection,
                        sessionId: sessionId,
                      ),
                      MediaFeedbackCards(
                        binding: feedbackBinding,
                        entries: feedbackEntries,
                        onOpenCode: onOpenGitScreen == null
                            ? null
                            : () =>
                                  onOpenGitScreen!(attachedDiffSelection.value),
                      ),
                      ChatInputBar(
                        inputController: inputController,
                        status: status,
                        hasInputText:
                            !inputBlocked &&
                            !isSending.value &&
                            (hasInputText.value ||
                                attachedImages.value.isNotEmpty ||
                                attachedDiffSelection.value != null ||
                                feedbackEntries.isNotEmpty ||
                                githubItems.isNotEmpty),
                        isInputEmpty: isInputEmpty.value,
                        isVoiceAvailable:
                            !settings.hideVoiceInput && voice.isAvailable,
                        isRecording: voice.isRecording,
                        onSend: sendMessage,
                        busySendDelivery: busyDelivery,
                        onSendLongPress: busyDelivery == null
                            ? null
                            : () async {
                                HapticFeedback.mediumImpact();
                                final chosen = await showInputDeliverySheet(
                                  context,
                                  defaultDelivery: busyDelivery,
                                );
                                if (chosen != null && context.mounted) {
                                  await sendMessage(delivery: chosen);
                                }
                              },
                        onStop: stopSession,
                        onInterrupt: interruptSession,
                        onToggleVoice: voice.toggle,
                        onIndent: indent,
                        onDedent: dedent,
                        canDedent: canDedent.value,
                        onSlashCommand: insertSlashPrefix,
                        onMention: insertMention,
                        onSkillButton: insertSkillTrigger,
                        skillButton: skillButton,
                        isInMentionContext: isInMentionContext.value,
                        onShowPromptHistory: showPromptHistory,
                        onAttachImage: settings.openGalleryDirectly
                            ? pickImageFromGallery
                            : showAttachOptions,
                        onShowAttachmentOptions: settings.openGalleryDirectly
                            ? showAttachOptions
                            : null,
                        attachedImages: attachedImages.value,
                        editableSketchIndices: attachedSketchDocuments
                            .value
                            .keys
                            .toSet(),
                        onEditSketch: (index) => openSketch(imageIndex: index),
                        onAnnotateImage: (bytes) {
                          // The preview can outlive a pending removal or session change.
                          if (!context.mounted ||
                              activeSessionId.value != sessionId) {
                            return;
                          }
                          final index = attachedImages.value.indexWhere(
                            (image) => identical(image.bytes, bytes),
                          );
                          if (index >= 0) openSketch(imageIndex: index);
                        },
                        onClearImage: clearAttachment,
                        attachedDiffSelection: attachedDiffSelection.value,
                        onClearDiffSelection: clearDiffSelection,
                        onTapDiffPreview: onOpenGitScreen != null
                            ? () =>
                                  onOpenGitScreen!(attachedDiffSelection.value)
                            : null,
                        hintText: hintText,
                        onPasteImage: isDesktopPlatform ? tryPasteImage : null,
                        onPasteImageFromContextMenu: pasteFromClipboard,
                        onNativePasteImage: addNativePastedImage,
                        hasImageInClipboard: hasContextMenuClipboardImage,
                        imagePasteShortcut: settings.imagePasteShortcut,
                        focusRequests: composerFocusRequests,
                        onCompletionKeyEvent: (event) {
                          final result = handleCompletionKeyEvent(event);
                          if (result != KeyEventResult.ignored) return result;
                          return handleHistoryRecallKeyEvent(event);
                        },
                        onFocusChanged: (hasFocus) {
                          if (!hasFocus) hideAllCompletions();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

bool _isCompletionNextShortcut(KeyEvent event) {
  return _isControlStyleTextShortcut(
    event,
    key: LogicalKeyboardKey.keyN,
    controlCharacter: 0x0e,
  );
}

bool _isCompletionPreviousShortcut(KeyEvent event) {
  return _isControlStyleTextShortcut(
    event,
    key: LogicalKeyboardKey.keyP,
    controlCharacter: 0x10,
  );
}

bool _isCompletionStartShortcut(KeyEvent event) {
  return _isControlStyleTextShortcut(
    event,
    key: LogicalKeyboardKey.keyA,
    controlCharacter: 0x01,
  );
}

bool _isCompletionEndShortcut(KeyEvent event) {
  return _isControlStyleTextShortcut(
    event,
    key: LogicalKeyboardKey.keyE,
    controlCharacter: 0x05,
  );
}

bool _isControlStyleTextShortcut(
  KeyEvent event, {
  required LogicalKeyboardKey key,
  required int controlCharacter,
}) {
  if (event is! KeyDownEvent && event is! KeyRepeatEvent) return false;
  if (event.logicalKey != key) return false;

  final hardware = HardwareKeyboard.instance;
  if (hardware.isMetaPressed ||
      hardware.isAltPressed ||
      hardware.isShiftPressed) {
    return false;
  }
  if (hardware.isControlPressed) return true;

  // macOS can deliver Ctrl+letter text-editing bindings without the control
  // modifier set. Treat non-printing variants as shortcut input, while allowing
  // normal printable letters to keep filtering completion results.
  final character = event.character;
  if (character == null) return true;
  final runes = character.runes.toList(growable: false);
  return runes.length == 1 && runes.single == controlCharacter;
}

/// Detect MIME type from image bytes using magic bytes.
///
/// On Android, [image_picker] with `imageQuality` re-encodes to JPEG but may
/// keep the original file extension (e.g. `.png`). Relying on the extension
/// causes a mismatch between `media_type` and the actual image content,
/// which the Claude API rejects. Inspecting magic bytes is reliable.
String _detectMimeType(Uint8List bytes, String fallbackPath) {
  if (bytes.length >= 8) {
    // PNG: 89 50 4E 47 0D 0A 1A 0A
    if (bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'image/png';
    }
    // JPEG: FF D8 FF
    if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) {
      return 'image/jpeg';
    }
    // GIF: 47 49 46 38
    if (bytes[0] == 0x47 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x38) {
      return 'image/gif';
    }
    // WebP: RIFF....WEBP
    if (bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes.length >= 12 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return 'image/webp';
    }
  }
  // Fallback: guess from extension
  final ext = fallbackPath.split('.').last.toLowerCase();
  return switch (ext) {
    'png' => 'image/png',
    'gif' => 'image/gif',
    'webp' => 'image/webp',
    _ => 'image/jpeg',
  };
}

/// Extract the file query after the last '@' before cursor position.
/// Returns null if no active @-mention is being typed.
String? _extractMentionQuery(String text, int cursorPos) {
  return _extractTriggerQuery(text, cursorPos, trigger: '@');
}

/// `$name` alias of a Claude skill so it can be completed with `$`.
SlashCommand _dollarAlias(SlashCommand command) => SlashCommand(
  command: '\$${command.command.substring(1)}',
  description: command.description,
  icon: command.icon,
  category: SlashCommandCategory.skill,
);

String? _extractTriggerQuery(
  String text,
  int cursorPos, {
  required String trigger,
}) {
  if (cursorPos < 0) return null;
  final beforeCursor = text.substring(0, cursorPos);
  final triggerIndex = beforeCursor.lastIndexOf(trigger);
  if (triggerIndex < 0) return null;
  if (triggerIndex > 0 &&
      !RegExp(r'[\s(\[{:,;]').hasMatch(beforeCursor[triggerIndex - 1])) {
    return null;
  }
  final query = beforeCursor.substring(triggerIndex + 1);
  if (query.contains(RegExp(r'\s'))) return null;
  return query;
}

void _insertTrigger(TextEditingController controller, String trigger) {
  final text = controller.text;
  final cursorPos = controller.selection.baseOffset;
  final pos = cursorPos < 0 ? text.length : cursorPos;
  final before = text.substring(0, pos);
  final after = text.substring(pos);
  final needSpace = before.isNotEmpty && !RegExp(r'\s$').hasMatch(before);
  final insertion = needSpace ? ' $trigger' : trigger;
  // One update, so listeners see the new text with its cursor and can open
  // completion even when the field had no selection yet.
  controller.value = TextEditingValue(
    text: '$before$insertion$after',
    selection: TextSelection.collapsed(offset: pos + insertion.length),
  );
}

void _replaceActiveTriggerQuery(
  TextEditingController controller, {
  required String trigger,
  required String replacement,
}) {
  final text = controller.text;
  final cursorPos = controller.selection.baseOffset;
  final pos = cursorPos < 0 ? text.length : cursorPos;
  final before = text.substring(0, pos);
  final triggerIndex = before.lastIndexOf(trigger);
  if (triggerIndex < 0) {
    _insertTrigger(controller, trigger);
    return;
  }
  final after = text.substring(pos);
  final nextText = '${before.substring(0, triggerIndex)}$replacement$after';
  final nextOffset = triggerIndex + replacement.length;
  controller.text = nextText;
  controller.selection = TextSelection.collapsed(offset: nextOffset);
}

/// Check if the current cursor line has leading spaces.
bool _currentLineHasLeadingSpaces(TextEditingController controller) {
  final text = controller.text;
  if (text.isEmpty) return false;
  final cursorPos = controller.selection.baseOffset;
  if (cursorPos < 0) return false;

  // Find line start
  final beforeCursor = text.substring(0, cursorPos);
  final lineStart = beforeCursor.lastIndexOf('\n') + 1;
  final lineEnd = text.indexOf('\n', lineStart);
  final line = text.substring(lineStart, lineEnd < 0 ? text.length : lineEnd);
  return line.startsWith(' ');
}

void _setPortalVisibility(
  OverlayPortalController controller, {
  required bool visible,
}) {
  void update() {
    if (visible) {
      controller.show();
    } else {
      controller.hide();
    }
  }

  if (WidgetsBinding.instance.schedulerPhase ==
      SchedulerPhase.persistentCallbacks) {
    WidgetsBinding.instance.addPostFrameCallback((_) => update());
    return;
  }
  update();
}

/// Apply indent or dedent to the current line(s).
void _applyIndent(
  TextEditingController controller,
  String spaces, {
  required bool isIndent,
}) {
  final text = controller.text;
  final selection = controller.selection;

  if (!selection.isValid) return;

  // Determine line range
  final selStart = selection.start;
  final selEnd = selection.end;

  // Find first line start
  final beforeStart = text.substring(0, selStart);
  final firstLineStart = beforeStart.lastIndexOf('\n') + 1;

  // Find last line end
  final effectiveSelectionEnd =
      !selection.isCollapsed &&
          selEnd > selStart &&
          text.codeUnitAt(selEnd - 1) == 10
      ? selEnd - 1
      : selEnd;
  final lastLineEnd = text.indexOf('\n', effectiveSelectionEnd);
  var endPos = lastLineEnd < 0 ? text.length : lastLineEnd;
  endPos = _extendThroughListDescendants(text, endPos, isIndent: isIndent);

  // Extract the block of lines
  final block = text.substring(firstLineStart, endPos);
  final lines = block.split('\n');

  final modifiedLines = <String>[];
  final offsetEdits = <_TextOffsetEdit>[];
  var charsSoFar = firstLineStart;

  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    String newLine;

    if (isIndent) {
      newLine = '$spaces$line';
      offsetEdits.add(
        _TextOffsetEdit(
          start: charsSoFar,
          end: charsSoFar,
          replacementLength: spaces.length,
        ),
      );
    } else {
      // Remove up to `spaces.length` leading spaces
      var removeCount = 0;
      for (var j = 0; j < spaces.length && j < line.length; j++) {
        if (line[j] == ' ') {
          removeCount++;
        } else {
          break;
        }
      }
      newLine = line.substring(removeCount);
      if (removeCount > 0) {
        offsetEdits.add(
          _TextOffsetEdit(
            start: charsSoFar,
            end: charsSoFar + removeCount,
            replacementLength: 0,
          ),
        );
      }
    }

    modifiedLines.add(newLine);
    charsSoFar += line.length + 1; // +1 for \n
  }

  final newBlock = modifiedLines.join('\n');
  final newText =
      text.substring(0, firstLineStart) + newBlock + text.substring(endPos);

  final newBaseOffset = _transformOffset(
    selection.baseOffset,
    offsetEdits,
  ).clamp(0, newText.length);
  final newExtentOffset = _transformOffset(
    selection.extentOffset,
    offsetEdits,
  ).clamp(0, newText.length);

  var nextValue = TextEditingValue(
    text: newText,
    selection: selection.isCollapsed
        ? TextSelection.collapsed(offset: newBaseOffset)
        : TextSelection(
            baseOffset: newBaseOffset,
            extentOffset: newExtentOffset,
            affinity: selection.affinity,
            isDirectional: selection.isDirectional,
          ),
  );
  if (newBlock != block) {
    nextValue = renumberOrderedListsInRange(
      nextValue,
      startOffset: firstLineStart,
      endOffset: firstLineStart + newBlock.length,
      fenceReferenceText: text,
    );
  }
  controller.value = nextValue;
}

int _extendThroughListDescendants(
  String text,
  int end, {
  required bool isIndent,
}) {
  if (end <= 0) return end;
  final lastLineStart = text.lastIndexOf('\n', end - 1) + 1;
  final parentIndent = _listIndent(text.substring(lastLineStart, end));
  if (parentIndent == null || (!isIndent && parentIndent == 0)) return end;

  var extendedEnd = end;
  while (extendedEnd < text.length) {
    final childStart = extendedEnd + 1;
    final childEnd = text.indexOf('\n', childStart);
    final resolvedEnd = childEnd < 0 ? text.length : childEnd;
    final childLine = text.substring(childStart, resolvedEnd);
    if (childLine.trim().isEmpty) break;
    final childIndent = _listIndent(childLine) ?? _leadingSpaceCount(childLine);
    if (childIndent <= parentIndent) break;
    extendedEnd = resolvedEnd;
  }
  return extendedEnd;
}

int? _listIndent(String line) {
  final match = RegExp(r'^( *)(?:\d+[.)]|[-*+])[ \t]+').firstMatch(line);
  return match?.group(1)!.length;
}

int _leadingSpaceCount(String line) {
  var count = 0;
  while (count < line.length && line.codeUnitAt(count) == 32) {
    count++;
  }
  return count;
}

int _transformOffset(int offset, List<_TextOffsetEdit> edits) {
  final descending = [...edits]..sort((a, b) => b.start.compareTo(a.start));
  var transformed = offset;
  for (final edit in descending) {
    if (edit.start == edit.end) {
      if (transformed >= edit.start) transformed += edit.replacementLength;
      continue;
    }
    if (transformed <= edit.start) continue;
    if (transformed >= edit.end) {
      transformed += edit.replacementLength - (edit.end - edit.start);
    } else {
      transformed = edit.start;
    }
  }
  return transformed;
}

class _TextOffsetEdit {
  final int start;
  final int end;
  final int replacementLength;

  const _TextOffsetEdit({
    required this.start,
    required this.end,
    required this.replacementLength,
  });
}

/// Keeps the prompt history above the on-screen keyboard.
///
/// The sheet is at most 70% of the screen, plus the keyboard's height while
/// it is up, so the rows stay visible during a search.
class _PromptHistorySheetFrame extends StatelessWidget {
  const _PromptHistorySheetFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final inset = media.viewInsets.bottom;
    final padded = Padding(
      padding: EdgeInsets.only(bottom: inset),
      child: child,
    );
    final screen = media.size.height;
    final wanted = screen * 0.7 + inset;
    final available = screen - media.viewPadding.top - 16;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: wanted < available ? wanted : available,
      ),
      child: padded,
    );
  }
}
