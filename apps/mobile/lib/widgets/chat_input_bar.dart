import 'shortcut_tooltip.dart';

import 'dart:convert';
import 'dart:async';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show kSecondaryMouseButton;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../features/media_feedback/media_feedback_scope.dart';
import '../features/media_feedback/state/media_feedback_state.dart';
import '../l10n/app_localizations.dart';
import '../models/image_paste_shortcut.dart';
import '../models/messages.dart';
import '../services/native_paste_bridge.dart';
import 'ios_image_paste_context_menu.dart';
import '../utils/platform_helper.dart';
import '../utils/diff_parser.dart';
import 'bubbles/image_preview.dart';
import 'duo/duo_control_strip.dart';
import 'soft_keyboard_dismissal.dart';
import 'frosted_composer.dart';

/// What the composer's skill button inserts and what it offers.
enum ComposerSkillButtonTarget {
  /// Codex: `$` completes skills and apps.
  skillOrApp,

  /// Claude: skills only.
  skill,

  /// Antigravity: commands and skills share one list.
  commandOrSkill,
}

/// The skill button next to `@`, adapted to the session's agent.
class ComposerSkillButton {
  const ComposerSkillButton({required this.trigger, required this.target});

  /// `/` or `$`, the character the button inserts.
  final String trigger;
  final ComposerSkillButtonTarget target;

  @override
  bool operator ==(Object other) =>
      other is ComposerSkillButton &&
      other.trigger == trigger &&
      other.target == target;

  @override
  int get hashCode => Object.hash(trigger, target);
}

/// Bottom input bar with slash-command button, text field, and action buttons.
///
/// Pure presentation — all actions are dispatched via callbacks.
///
/// Desktop keyboard shortcuts (handled in [_InputTextField]):
/// - Tab: indent current line(s)
/// - Shift+Tab: dedent current line(s)
/// - Active completion overlays handle navigation/selection first.
class ChatInputBar extends StatelessWidget {
  final TextEditingController inputController;
  final ProcessStatus status;
  final bool hasInputText;
  final bool isInputEmpty;
  final bool isVoiceAvailable;
  final bool isRecording;
  final VoidCallback onSend;

  /// Long-press on the send button while the agent is working. Used to pick
  /// the non-default steer/queue delivery.
  final VoidCallback? onSendLongPress;

  /// Delivery used by a tap on the send button while the agent is working.
  /// Null keeps the plain send icon.
  final InputDelivery? busySendDelivery;
  final VoidCallback onStop;
  final VoidCallback onInterrupt;
  final VoidCallback onToggleVoice;
  final VoidCallback onIndent;
  final VoidCallback onDedent;
  final bool canDedent;
  final VoidCallback onSlashCommand;
  final VoidCallback onMention;

  /// Inserts the skill trigger at the cursor. Shown next to `@` when
  /// [skillButton] is set.
  final VoidCallback? onSkillButton;
  final bool isInMentionContext;

  /// Look of the skill button for the session's agent; null hides it.
  final ComposerSkillButton? skillButton;
  final VoidCallback? onShowPromptHistory;
  final VoidCallback? onAttachImage;
  final VoidCallback? onShowAttachmentOptions;
  final List<({Uint8List bytes, String mimeType})> attachedImages;
  final Set<int> editableSketchIndices;
  final ValueChanged<int>? onEditSketch;
  final ValueChanged<Uint8List>? onAnnotateImage;
  final void Function([int? index])? onClearImage;
  final DiffSelection? attachedDiffSelection;
  final VoidCallback? onClearDiffSelection;
  final VoidCallback? onTapDiffPreview;
  final String? hintText;

  /// Callback to paste an image from clipboard (desktop only).
  /// When set, [imagePasteShortcut] attempts image paste.
  /// Returns true if an image was found and pasted.
  final Future<bool> Function()? onPasteImage;

  /// Callback to paste an image from the text field context menu.
  final Future<void> Function()? onPasteImageFromContextMenu;

  /// Receives an image already read by the iOS system paste menu action.
  final void Function(Uint8List bytes, String mimeType)? onNativePasteImage;

  /// Returns whether the clipboard currently contains a supported image.
  final Future<bool> Function()? hasImageInClipboard;

  /// Shortcut used to attach an image from the clipboard on desktop.
  final ImagePasteShortcut imagePasteShortcut;

  /// Handles keyboard events while an input completion overlay is open.
  final KeyEventResult Function(KeyEvent event)? onCompletionKeyEvent;

  /// Each notification moves keyboard focus to the text field.
  final Listenable? focusRequests;

  /// Called when the input text field gains or loses focus.
  final ValueChanged<bool>? onFocusChanged;

  const ChatInputBar({
    super.key,
    required this.inputController,
    required this.status,
    required this.hasInputText,
    this.isInputEmpty = true,
    required this.isVoiceAvailable,
    required this.isRecording,
    required this.onSend,
    this.onSendLongPress,
    this.busySendDelivery,
    required this.onStop,
    required this.onInterrupt,
    required this.onToggleVoice,
    required this.onIndent,
    required this.onDedent,
    this.canDedent = true,
    required this.onSlashCommand,
    required this.onMention,
    this.onSkillButton,
    this.isInMentionContext = false,
    this.skillButton,
    this.onShowPromptHistory,
    this.onAttachImage,
    this.onShowAttachmentOptions,
    this.attachedImages = const [],
    this.editableSketchIndices = const {},
    this.onEditSketch,
    this.onAnnotateImage,
    this.onClearImage,
    this.attachedDiffSelection,
    this.onClearDiffSelection,
    this.onTapDiffPreview,
    this.hintText,
    this.onPasteImage,
    this.onPasteImageFromContextMenu,
    this.onNativePasteImage,
    this.hasImageInClipboard,
    this.imagePasteShortcut = ImagePasteShortcut.ctrlV,
    this.onCompletionKeyEvent,
    this.focusRequests,
    this.onFocusChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    // On iPhone Duo the send / stop / voice action moves to the bottom of the
    // control strip, next to the composer.
    final stripMode = DuoStripBottomSlot.isStripMode(context);
    final frosted = FrostedComposer.of(context);
    return Container(
      padding: EdgeInsets.only(
        left: 8,
        right: 8,
        top: 8,
        bottom: MediaQuery.of(context).padding.bottom + 8,
      ),
      // On frosted glass the composer frame paints the background. Keep a
      // decoration either way: a null one changes Container's subtree and
      // would rebuild the text field, dropping focus and the keyboard.
      decoration: frosted
          ? const BoxDecoration()
          : BoxDecoration(
              color: cs.surface,
              border: Border(
                top: BorderSide(
                  color: cs.outlineVariant.withValues(alpha: 0.45),
                  width: 0.5,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 6,
                  offset: const Offset(0, -1),
                ),
              ],
            ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (attachedDiffSelection != null)
            _DiffPreview(
              selection: attachedDiffSelection!,
              onTap: onTapDiffPreview,
              onClear: onClearDiffSelection,
            ),
          if (attachedImages.isNotEmpty)
            _ImagePreview(
              images: attachedImages,
              onClearImage: onClearImage,
              editableSketchIndices: editableSketchIndices,
              onEditSketch: onEditSketch,
              onAnnotateImage: onAnnotateImage,
            ),
          _InputTextField(
            controller: inputController,
            status: status,
            hintText: hintText,
            onSend: onSend,
            hasInputText: hasInputText,
            onPasteImage: onPasteImage,
            onPasteImageFromContextMenu: onPasteImageFromContextMenu,
            onNativePasteImage: onNativePasteImage,
            hasImageInClipboard: hasImageInClipboard,
            imagePasteShortcut: imagePasteShortcut,
            onCompletionKeyEvent: onCompletionKeyEvent,
            focusRequests: focusRequests,
            onFocusChanged: onFocusChanged,
            onIndent: onIndent,
            onDedent: onDedent,
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: isInputEmpty
                    ? _SlashCommandButton(
                        key: const ValueKey('slash_command_button'),
                        onTap: onSlashCommand,
                      )
                    : _DedentButton(
                        key: const ValueKey('dedent_button'),
                        onTap: onDedent,
                        enabled: canDedent,
                      ),
              ),
              const SizedBox(width: 4),
              _IndentButton(onTap: onIndent),
              const SizedBox(width: 4),
              _MentionButton(onTap: onMention, enabled: !isInMentionContext),
              if (skillButton case final skillButton?) ...[
                const SizedBox(width: 4),
                _SkillButton(spec: skillButton, onTap: onSkillButton ?? () {}),
              ],
              const SizedBox(width: 4),
              _AttachButton(
                hasAttachment: attachedImages.isNotEmpty,
                imageCount: attachedImages.length,
                onTap: onAttachImage,
                onLongPress: onShowAttachmentOptions,
              ),
              if (onShowPromptHistory != null) ...[
                const SizedBox(width: 4),
                _HistoryButton(onTap: onShowPromptHistory!),
              ],
              const Spacer(),
              if (stripMode)
                DuoStripBottomSlot(
                  child: _StripPrimaryAction(
                    status: status,
                    hasInputText: hasInputText,
                    isVoiceAvailable: isVoiceAvailable,
                    isRecording: isRecording,
                    onSend: onSend,
                    onSendLongPress: onSendLongPress,
                    busySendDelivery: busySendDelivery,
                    onStop: onStop,
                    onInterrupt: onInterrupt,
                    onToggleVoice: onToggleVoice,
                  ),
                )
              else ...[
                if (isVoiceAvailable) ...[
                  _VoiceButton(isRecording: isRecording, onTap: onToggleVoice),
                  const SizedBox(width: 6),
                ],
                _ActionButton(
                  status: status,
                  hasInputText: hasInputText,
                  onSend: onSend,
                  onSendLongPress: onSendLongPress,
                  busySendDelivery: busySendDelivery,
                  onStop: onStop,
                  onInterrupt: onInterrupt,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Low-chrome secondary toolbar button: transparent at rest with ripple/hover
/// feedback only, keeping the primary Send button as the visual anchor.
class _ComposerToolbarButton extends StatelessWidget {
  const _ComposerToolbarButton({
    required this.tooltip,
    required this.child,
    this.shortcutId,
    this.inkWellKey,
    this.onTap,
    this.onLongPress,
    this.backgroundColor,
    this.enabled = true,
  });

  final String tooltip;
  final String? shortcutId;
  final Widget child;
  final Key? inkWellKey;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? backgroundColor;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final button = ShortcutTooltip(
      message: tooltip,
      shortcutId: shortcutId,
      child: Material(
        color: backgroundColor ?? Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          key: inkWellKey,
          borderRadius: BorderRadius.circular(18),
          hoverColor: cs.onSurface.withValues(alpha: 0.06),
          onTap: enabled ? onTap : null,
          onLongPress: enabled ? onLongPress : null,
          child: SizedBox(width: 36, height: 36, child: Center(child: child)),
        ),
      ),
    );
    if (enabled) return button;
    return Opacity(opacity: 0.38, child: button);
  }
}

class _IndentButton extends StatelessWidget {
  const _IndentButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    return _ComposerToolbarButton(
      tooltip: l.tooltipIndent,
      inkWellKey: const ValueKey('indent_button'),
      onTap: onTap,
      child: Icon(
        Icons.format_indent_increase,
        size: 18,
        color: cs.onSurfaceVariant,
      ),
    );
  }
}

class _DedentButton extends StatelessWidget {
  const _DedentButton({super.key, required this.onTap, required this.enabled});
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    return _ComposerToolbarButton(
      tooltip: l.tooltipDedent,
      onTap: onTap,
      enabled: enabled,
      child: Icon(
        Icons.format_indent_decrease,
        size: 18,
        color: cs.onSurfaceVariant,
      ),
    );
  }
}

class _SlashCommandButton extends StatelessWidget {
  const _SlashCommandButton({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    return _ComposerToolbarButton(
      tooltip: l.tooltipSlashCommand,
      onTap: onTap,
      child: Text(
        '/',
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: cs.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _MentionButton extends StatelessWidget {
  const _MentionButton({required this.onTap, required this.enabled});
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    return _ComposerToolbarButton(
      tooltip: l.tooltipMention,
      inkWellKey: const ValueKey('mention_button'),
      onTap: onTap,
      enabled: enabled,
      child: Text(
        '@',
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: cs.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _SkillButton extends StatelessWidget {
  const _SkillButton({required this.spec, required this.onTap});
  final ComposerSkillButton spec;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    return _ComposerToolbarButton(
      tooltip: switch (spec.target) {
        ComposerSkillButtonTarget.skillOrApp => l.tooltipDollarMention,
        ComposerSkillButtonTarget.skill => l.tooltipSkill,
        ComposerSkillButtonTarget.commandOrSkill => l.tooltipSlashCommand,
      },
      inkWellKey: const ValueKey('skill_button'),
      onTap: onTap,
      // `/` already labels the command button, so a `/` trigger shows the
      // icon skills have in the completion list instead.
      child: spec.trigger == r'$'
          ? Text(
              r'$',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: cs.onSurfaceVariant,
              ),
            )
          : Icon(
              Icons.extension_outlined,
              size: 18,
              color: cs.onSurfaceVariant,
            ),
    );
  }
}

class _AttachButton extends StatelessWidget {
  const _AttachButton({
    required this.hasAttachment,
    required this.imageCount,
    required this.onTap,
    this.onLongPress,
  });
  final bool hasAttachment;
  final int imageCount;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    return _ComposerToolbarButton(
      tooltip: onLongPress == null
          ? l.tooltipAttachImage
          : '${l.tooltipAttachImage}\n${l.tooltipAttachmentOptions}',
      inkWellKey: const ValueKey('attach_image_button'),
      onTap: onTap,
      onLongPress: onLongPress,
      backgroundColor: hasAttachment
          ? FrostedComposer.fill(context, cs.primaryContainer)
          : null,
      child: hasAttachment
          ? Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(Icons.image, size: 18, color: cs.onPrimaryContainer),
                if (imageCount > 1)
                  Positioned(
                    top: -6,
                    right: -8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: cs.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$imageCount',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: cs.onPrimary,
                        ),
                      ),
                    ),
                  ),
              ],
            )
          : Icon(Icons.image_outlined, size: 18, color: cs.onSurfaceVariant),
    );
  }
}

class _HistoryButton extends StatelessWidget {
  const _HistoryButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    return _ComposerToolbarButton(
      tooltip: l.tooltipPromptHistory,
      shortcutId: 'prompt_history',
      inkWellKey: const ValueKey('prompt_history_button'),
      onTap: onTap,
      child: Icon(Icons.history, size: 18, color: cs.onSurfaceVariant),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  const _ImagePreview({
    required this.images,
    required this.onClearImage,
    required this.editableSketchIndices,
    required this.onEditSketch,
    required this.onAnnotateImage,
  });
  final List<({Uint8List bytes, String mimeType})> images;
  final void Function([int? index])? onClearImage;
  final Set<int> editableSketchIndices;
  final ValueChanged<int>? onEditSketch;
  final ValueChanged<Uint8List>? onAnnotateImage;

  Future<void> _previewImage(BuildContext context, Uint8List bytes) async {
    final feedback = MediaFeedbackBinding.maybeOf(context);
    final mimeType =
        images
            .where((image) => identical(image.bytes, bytes))
            .firstOrNull
            ?.mimeType ??
        'image/png';
    final draw = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => FullScreenImageViewer(
          bytes: bytes,
          allowDrawing: onAnnotateImage != null,
          feedback: feedback,
          feedbackMedia: FeedbackMedia(
            key: 'attachment:${sha256.convert(bytes)}',
            label: AppLocalizations.of(context).mediaFeedbackComments,
            base64: base64Encode(bytes),
            mimeType: mimeType,
          ),
        ),
      ),
    );
    if (context.mounted && draw == true) onAnnotateImage?.call(bytes);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: SizedBox(
        height: 80,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: images.length,
          separatorBuilder: (_, _) => const SizedBox(width: 6),
          itemBuilder: (_, index) {
            final isSketch =
                editableSketchIndices.contains(index) && onEditSketch != null;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                GestureDetector(
                  key: ValueKey('attached_image_$index'),
                  onTap: isSketch
                      ? () => onEditSketch!(index)
                      : () => _previewImage(context, images[index].bytes),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(
                      images[index].bytes,
                      height: 80,
                      width: 80,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                if (isSketch)
                  Positioned(
                    left: 4,
                    bottom: 4,
                    child: IgnorePointer(
                      child: Tooltip(
                        message: l.tooltipEditSketch,
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.all(Radius.circular(6)),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(
                              Icons.edit_outlined,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: Tooltip(
                    message: l.tooltipRemoveImage,
                    child: GestureDetector(
                      key: ValueKey('remove_attached_image_$index'),
                      onTap: () => onClearImage?.call(index),
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(4),
                        child: const Icon(
                          Icons.close,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DiffPreview extends StatelessWidget {
  const _DiffPreview({
    required this.selection,
    required this.onTap,
    required this.onClear,
  });
  final DiffSelection selection;
  final VoidCallback? onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    final previewSummary = summarizeDiffSelection(selection.diffText);
    final summaryParts = <String>[];
    if (previewSummary.changedLineCount > 0) {
      summaryParts.add(l.changedLines(previewSummary.changedLineCount));
    }
    if (previewSummary.hunkCount > 0) {
      summaryParts.add(l.hunkCount(previewSummary.hunkCount));
    } else if (previewSummary.fileCount > 0) {
      summaryParts.add(l.fileCount(previewSummary.fileCount));
    }

    final summary = summaryParts.isNotEmpty
        ? summaryParts.join(' · ')
        : l.fileCount(
            previewSummary.fileCount > 0 ? previewSummary.fileCount : 1,
          );

    final previewLines = <String>[];
    final filePath = previewSummary.primaryFilePath;
    if (filePath != null && filePath.isNotEmpty) {
      previewLines.add(filePath);
    }
    final hunkHeader = previewSummary.primaryHunkHeader;
    if (hunkHeader != null && hunkHeader.isNotEmpty) {
      previewLines.add(hunkHeader);
    }
    if (previewLines.isEmpty) {
      previewLines.add(summary);
    }
    final preview = previewLines.join('\n');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cs.outline.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(Icons.difference, size: 20, color: cs.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    summary,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    preview,
                    style: TextStyle(
                      fontSize: 10,
                      fontFamily: 'monospace',
                      color: cs.onSurface.withValues(alpha: 0.6),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Tooltip(
              message: l.tooltipClearDiff,
              child: GestureDetector(
                onTap: onClear,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(4),
                  child: const Icon(Icons.close, size: 14, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InputTextField extends StatefulWidget {
  const _InputTextField({
    required this.controller,
    required this.status,
    this.hintText,
    required this.onSend,
    required this.hasInputText,
    this.onPasteImage,
    this.onPasteImageFromContextMenu,
    this.onNativePasteImage,
    this.hasImageInClipboard,
    required this.imagePasteShortcut,
    this.onCompletionKeyEvent,
    this.focusRequests,
    this.onFocusChanged,
    this.onIndent,
    this.onDedent,
  });
  final TextEditingController controller;
  final ProcessStatus status;
  final String? hintText;
  final VoidCallback onSend;
  final bool hasInputText;

  /// Callback to paste an image from clipboard.
  /// Returns true if an image was pasted.
  final Future<bool> Function()? onPasteImage;

  /// Callback to paste an image from the long-press context menu.
  final Future<void> Function()? onPasteImageFromContextMenu;
  final void Function(Uint8List bytes, String mimeType)? onNativePasteImage;

  /// Returns whether the clipboard currently contains a supported image.
  final Future<bool> Function()? hasImageInClipboard;

  /// Shortcut used to attach an image from the clipboard on desktop.
  final ImagePasteShortcut imagePasteShortcut;

  /// Gives active completion overlays first chance to handle navigation,
  /// dismissal, and selection shortcuts.
  final KeyEventResult Function(KeyEvent event)? onCompletionKeyEvent;

  /// Each notification moves keyboard focus to the text field.
  final Listenable? focusRequests;

  /// Called when the input field gains or loses focus.
  final ValueChanged<bool>? onFocusChanged;

  /// Callback for Tab key (indent).
  final VoidCallback? onIndent;

  /// Callback for Shift+Tab key (dedent).
  final VoidCallback? onDedent;

  @override
  State<_InputTextField> createState() => _InputTextFieldState();
}

class _InputTextFieldState extends State<_InputTextField>
    with WidgetsBindingObserver {
  static _InputTextFieldState? _androidImeOwner;

  late final FocusNode _focusNode;
  late final ScrollController _scrollController;
  late final UndoHistoryController _undoController;
  var _androidImeResetPending = false;
  var _androidImeWasActiveBeforeInactive = false;
  var _clipboardProbeGeneration = 0;
  var _clipboardProbeFromSecondaryClick = false;
  var _hasImageInClipboard = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _focusNode = FocusNode(onKeyEvent: _handleKeyEvent);
    _scrollController = ScrollController();
    _undoController = UndoHistoryController();
    _focusNode.addListener(_handleFocusChanged);
    FocusManager.instance.addListener(_syncAndroidImeOwner);
    widget.focusRequests?.addListener(_focusNode.requestFocus);
  }

  @override
  void didUpdateWidget(covariant _InputTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imagePasteShortcut != widget.imagePasteShortcut) {
      _syncNativePasteBridge();
    }
    if (!identical(oldWidget.focusRequests, widget.focusRequests)) {
      oldWidget.focusRequests?.removeListener(_focusNode.requestFocus);
      widget.focusRequests?.addListener(_focusNode.requestFocus);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    FocusManager.instance.removeListener(_syncAndroidImeOwner);
    if (identical(_androidImeOwner, this)) _androidImeOwner = null;
    NativePasteBridge.instance.deactivate(this);
    widget.focusRequests?.removeListener(_focusNode.requestFocus);
    _focusNode.removeListener(_handleFocusChanged);
    _focusNode.dispose();
    _scrollController.dispose();
    _undoController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    switch (state) {
      case AppLifecycleState.inactive:
        _androidImeWasActiveBeforeInactive =
            identical(_androidImeOwner, this) &&
            (_focusNode.hasFocus || _hasAndroidImeInset);
      case AppLifecycleState.hidden ||
          AppLifecycleState.paused ||
          AppLifecycleState.detached:
        if (_androidImeResetPending ||
            (!_androidImeWasActiveBeforeInactive &&
                !_focusNode.hasFocus &&
                !(identical(_androidImeOwner, this) && _hasAndroidImeInset))) {
          return;
        }
        _androidImeResetPending = true;
        _resetAndroidIme();
      case AppLifecycleState.resumed:
        final shouldRepairStaleInset =
            _androidImeWasActiveBeforeInactive &&
            identical(_androidImeOwner, this) &&
            !_focusNode.hasFocus &&
            _hasAndroidImeInset;
        _androidImeWasActiveBeforeInactive = false;
        if (!_androidImeResetPending && !shouldRepairStaleInset) return;
        _androidImeResetPending = false;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _resetAndroidIme();
        });
    }
  }

  bool get _hasAndroidImeInset => isSoftKeyboardVisible(context);

  void _resetAndroidIme() {
    _focusNode.unfocus();
    if (identical(_androidImeOwner, this)) _androidImeOwner = null;
    unawaited(hideSoftKeyboard());
  }

  void _handleFocusChanged() {
    _syncAndroidImeOwner();
    _syncNativePasteBridge();
    widget.onFocusChanged?.call(_focusNode.hasFocus);
  }

  void _syncAndroidImeOwner() {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    if (_focusNode.hasFocus) {
      _androidImeOwner = this;
    } else if (FocusManager.instance.primaryFocus case final primaryFocus?
        when primaryFocus is! FocusScopeNode &&
            identical(_androidImeOwner, this)) {
      _androidImeOwner = null;
    }
  }

  void _syncNativePasteBridge() {
    if (_focusNode.hasFocus &&
        widget.imagePasteShortcut != ImagePasteShortcut.commandV) {
      NativePasteBridge.instance.activate(this, _handleNativeTextPaste);
    } else {
      NativePasteBridge.instance.deactivate(this);
    }
  }

  void _handlePointerDown(PointerDownEvent event) {
    final generation = ++_clipboardProbeGeneration;
    _clipboardProbeFromSecondaryClick =
        isDesktopPlatform && (event.buttons & kSecondaryMouseButton) != 0;
    _setHasImageInClipboard(false);
    if (widget.hasImageInClipboard == null) return;
    unawaited(_refreshClipboardImageAvailability(generation));
  }

  void _cancelClipboardProbe(PointerEvent event) {
    // On desktop, right-click fires PointerUp immediately before the context
    // menu resolves; keep the secondary-click probe alive so "Paste Image" can
    // appear in the menu.
    if (event is PointerUpEvent && _clipboardProbeFromSecondaryClick) {
      return;
    }
    _clipboardProbeFromSecondaryClick = false;
    _clipboardProbeGeneration++;
  }

  Future<void> _refreshClipboardImageAvailability(int generation) async {
    final probe = widget.hasImageInClipboard;
    if (probe == null) return;
    final hasImage = await probe();
    if (!mounted || generation != _clipboardProbeGeneration) return;
    _setHasImageInClipboard(hasImage);
  }

  void _setHasImageInClipboard(bool value) {
    if (_hasImageInClipboard == value) return;
    setState(() => _hasImageInClipboard = value);
  }

  bool _handleNativeTextPaste(String text) {
    if (!_focusNode.hasFocus || text.isEmpty) return false;
    _insertTextAtSelection(text);
    return true;
  }

  /// On desktop: Enter sends, Shift+Enter inserts newline,
  /// Tab indents, Shift+Tab dedents.
  /// Ctrl+K deletes to end of line, Ctrl+D deletes the next character.
  /// Image paste shortcuts attach clipboard images without blocking normal
  /// Cmd+V text paste unless the legacy Cmd+V mode is selected.
  ///
  /// In the default mode (Cmd+V on macOS, Ctrl+V elsewhere), text paste stays
  /// native while clipboard images are still probed asynchronously.
  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final isImeComposing =
        widget.controller.value.composing.isValid &&
        !widget.controller.value.composing.isCollapsed;
    if (!isImeComposing && widget.onCompletionKeyEvent != null) {
      final completionResult = widget.onCompletionKeyEvent!(event);
      if (completionResult == KeyEventResult.handled) {
        return completionResult;
      }
    }
    if (!isDesktopPlatform) return KeyEventResult.ignored;

    if (!isImeComposing) {
      if (_isControlStyleTextShortcut(
        event,
        key: LogicalKeyboardKey.keyK,
        controlCharacter: 0x0b,
      )) {
        _deleteToEndOfLine();
        return KeyEventResult.handled;
      }

      if (_isControlStyleTextShortcut(
        event,
        key: LogicalKeyboardKey.keyD,
        controlCharacter: 0x04,
      )) {
        _deleteForwardCharacter();
        return KeyEventResult.handled;
      }
    }

    final isModifier =
        HardwareKeyboard.instance.isMetaPressed ||
        HardwareKeyboard.instance.isControlPressed;
    if (widget.onPasteImage != null && _isImagePasteShortcut(event)) {
      if (widget.imagePasteShortcut == ImagePasteShortcut.ctrlV) {
        // Keep native text paste on all platforms, and independently attach
        // clipboard images such as screenshots when present.
        unawaited(_handleImagePasteOnly());
        return KeyEventResult.ignored;
      }
      if (widget.imagePasteShortcut == ImagePasteShortcut.commandV) {
        _handleImagePasteWithTextFallback();
      } else {
        _handleImagePasteOnly();
      }
      return KeyEventResult.handled;
    }

    // Tab / Shift+Tab: indent / dedent (IDE-like)
    if (event.logicalKey == LogicalKeyboardKey.tab && !isModifier) {
      if (isImeComposing) {
        return KeyEventResult.ignored;
      }
      if (HardwareKeyboard.instance.isShiftPressed) {
        widget.onDedent?.call();
      } else {
        widget.onIndent?.call();
      }
      return KeyEventResult.handled;
    }

    if (event.logicalKey != LogicalKeyboardKey.enter) {
      return KeyEventResult.ignored;
    }
    // IME変換中はEnterを無視（変換確定に使われるため）
    if (isImeComposing) {
      return KeyEventResult.ignored;
    }
    final isShiftPressed = HardwareKeyboard.instance.isShiftPressed;
    if (isShiftPressed) {
      // Shift+Enter: let TextField handle newline insertion
      return KeyEventResult.ignored;
    }
    // Enter without Shift: send message
    if (widget.hasInputText) {
      widget.onSend();
    }
    return KeyEventResult.handled;
  }

  bool _isControlStyleTextShortcut(
    KeyEvent event, {
    required LogicalKeyboardKey key,
    required int controlCharacter,
    bool allowNullCharacter = true,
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
    // modifier set. Treat non-printing variants as shortcut input, while
    // allowing normal printable letters to be typed.
    final character = event.character;
    if (character == null) return allowNullCharacter;
    final runes = character.runes.toList(growable: false);
    return runes.length == 1 && runes.single == controlCharacter;
  }

  void _deleteToEndOfLine() {
    final value = widget.controller.value;
    final selection = value.selection;
    if (!selection.isValid) return;

    final text = value.text;
    if (!selection.isCollapsed) {
      _applyEditingValue(
        _replaceRange(value, selection.start, selection.end, ''),
      );
      return;
    }

    final cursor = selection.baseOffset;
    final lineEnd = text.indexOf('\n', cursor);
    final end = lineEnd < 0 ? text.length : lineEnd;
    if (end == cursor) return;
    _applyEditingValue(_replaceRange(value, cursor, end, ''));
  }

  void _deleteForwardCharacter() {
    final value = widget.controller.value;
    final selection = value.selection;
    if (!selection.isValid) return;

    if (!selection.isCollapsed) {
      _applyEditingValue(
        _replaceRange(value, selection.start, selection.end, ''),
      );
      return;
    }

    final cursor = selection.baseOffset;
    final text = value.text;
    if (cursor < 0 || cursor >= text.length) return;
    // Delete the whole next grapheme cluster so surrogate pairs and
    // multi-code-point emoji are not split.
    final range = CharacterRange.at(text, cursor);
    final end = range.moveNext()
        ? text.length - range.stringAfterLength
        : cursor + 1;
    _applyEditingValue(_replaceRange(value, cursor, end, ''));
  }

  TextEditingValue _replaceRange(
    TextEditingValue value,
    int start,
    int end,
    String replacement,
  ) {
    final text = value.text;
    final normalizedStart = start.clamp(0, text.length);
    final normalizedEnd = end.clamp(normalizedStart, text.length);
    final newText =
        text.substring(0, normalizedStart) +
        replacement +
        text.substring(normalizedEnd);
    final newCursor = normalizedStart + replacement.length;
    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newCursor),
    );
  }

  bool _isImagePasteShortcut(KeyEvent event) {
    if (event.logicalKey != LogicalKeyboardKey.keyV ||
        HardwareKeyboard.instance.isShiftPressed) {
      return false;
    }
    final hardware = HardwareKeyboard.instance;
    final isMacOS = defaultTargetPlatform == TargetPlatform.macOS;
    return switch (widget.imagePasteShortcut) {
      // On macOS the native paste modifier is Cmd, not Ctrl. Accept Cmd+V
      // so screenshots on the clipboard get attached alongside a normal paste.
      // Cmd+Alt+V is left alone so it stays available as a native paste.
      ImagePasteShortcut.ctrlV =>
        isMacOS
            ? (hardware.isMetaPressed &&
                  !hardware.isControlPressed &&
                  !hardware.isAltPressed)
            : (!hardware.isMetaPressed &&
                  _isControlStyleTextShortcut(
                    event,
                    key: LogicalKeyboardKey.keyV,
                    controlCharacter: 0x16,
                    allowNullCharacter: false,
                  )),
      ImagePasteShortcut.commandV =>
        hardware.isMetaPressed && !hardware.isControlPressed,
    };
  }

  Future<void> _handleImagePasteOnly() async {
    await widget.onPasteImage!();
  }

  Future<void> _handleImagePasteWithTextFallback() async {
    // Try image paste first
    final pasted = await widget.onPasteImage!();
    if (pasted) return;

    // Fall back to text paste from system clipboard
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null && data!.text!.isNotEmpty) {
      _insertTextAtSelection(data.text!);
    }
  }

  void _insertTextAtSelection(String insertedText) {
    final normalized = insertedText
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n');
    final text = widget.controller.text;
    final selection = widget.controller.selection;
    final start = selection.start < 0 ? text.length : selection.start;
    final end = selection.end < 0 ? text.length : selection.end;
    final normalizedStart = start.clamp(0, text.length);
    final normalizedEnd = end.clamp(normalizedStart, text.length);
    final newText =
        text.substring(0, normalizedStart) +
        normalized +
        text.substring(normalizedEnd);
    final newCursor = normalizedStart + normalized.length;
    _applyEditingValue(
      TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: newCursor),
      ),
    );
  }

  EditableTextState? _findEditableTextState() {
    return _focusNode.context?.findAncestorStateOfType<EditableTextState>();
  }

  /// Applies a user-triggered edit through [EditableTextState] when available
  /// so undo history (Cmd+Z), macOS IME state, input formatters, and scroll
  /// position stay in sync.
  void _applyEditingValue(TextEditingValue nextValue) {
    final editable = _findEditableTextState();
    if (editable != null) {
      editable.userUpdateTextEditingValue(
        nextValue,
        SelectionChangedCause.keyboard,
      );
      editable.bringIntoView(nextValue.selection.extent);
    } else {
      widget.controller.value = nextValue;
    }
  }

  Widget _buildContextMenu(
    BuildContext context,
    EditableTextState editableTextState,
  ) {
    final pasteImage = widget.onPasteImageFromContextMenu;
    if (SystemContextMenu.isSupportedByField(editableTextState)) {
      final items = SystemContextMenu.getDefaultItems(editableTextState);
      if (pasteImage != null && _hasImageInClipboard) {
        _insertAfterSystemPaste(
          items,
          IOSSystemContextMenuItemCustom(
            title: AppLocalizations.of(context).pasteImage,
            onPressed: () {
              unawaited(pasteImage());
            },
          ),
        );
      }
      final systemMenu = SystemContextMenu.editableText(
        editableTextState: editableTextState,
        items: items,
      );
      final onNativeImage = widget.onNativePasteImage;
      if (_hasImageInClipboard && onNativeImage != null) {
        return IOSImagePasteContextMenu(
          editableTextState: editableTextState,
          onImage: onNativeImage,
          fallback: systemMenu,
        );
      }
      return systemMenu;
    }

    final items = List<ContextMenuButtonItem>.of(
      editableTextState.contextMenuButtonItems,
    );
    if (pasteImage != null && _hasImageInClipboard) {
      _insertAfterFlutterPaste(
        items,
        ContextMenuButtonItem(
          label: AppLocalizations.of(context).pasteImage,
          onPressed: () {
            editableTextState.hideToolbar();
            unawaited(pasteImage());
          },
        ),
      );
    }
    return AdaptiveTextSelectionToolbar.buttonItems(
      buttonItems: items,
      anchors: editableTextState.contextMenuAnchors,
    );
  }

  void _insertAfterSystemPaste(
    List<IOSSystemContextMenuItem> items,
    IOSSystemContextMenuItemCustom pasteImageItem,
  ) {
    final pasteIndex = items.indexWhere(
      (item) => item is IOSSystemContextMenuItemPaste,
    );
    items.insert(pasteIndex < 0 ? 0 : pasteIndex + 1, pasteImageItem);
  }

  void _insertAfterFlutterPaste(
    List<ContextMenuButtonItem> items,
    ContextMenuButtonItem pasteImageItem,
  ) {
    final pasteIndex = items.indexWhere(
      (item) => item.type == ContextMenuButtonType.paste,
    );
    items.insert(pasteIndex < 0 ? 0 : pasteIndex + 1, pasteImageItem);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    return Listener(
      key: const ValueKey('message_input_clipboard_listener'),
      onPointerDown: _handlePointerDown,
      onPointerUp: _cancelClipboardProbe,
      onPointerCancel: _cancelClipboardProbe,
      child: Scrollbar(
        controller: _scrollController,
        child: TextField(
          key: const ValueKey('message_input'),
          focusNode: _focusNode,
          controller: widget.controller,
          scrollController: _scrollController,
          undoController: _undoController,
          decoration: InputDecoration(
            hintText: widget.hintText ?? l.messagePlaceholder,
            filled: true,
            fillColor: FrostedComposer.fill(context, cs.surfaceContainerLow),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: BorderSide(color: cs.outlineVariant, width: 0.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: BorderSide(
                color: cs.primary.withValues(alpha: 0.5),
                width: 1.5,
              ),
            ),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
          ),
          enabled: widget.status != ProcessStatus.starting,
          autofillHints: null,
          maxLines: isDesktopPlatform ? 12 : 6,
          minLines: 1,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          contextMenuBuilder: _buildContextMenu,
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.status,
    required this.hasInputText,
    required this.onSend,
    this.onSendLongPress,
    this.busySendDelivery,
    required this.onStop,
    required this.onInterrupt,
  });
  final ProcessStatus status;
  final bool hasInputText;
  final VoidCallback onSend;
  final VoidCallback? onSendLongPress;
  final InputDelivery? busySendDelivery;
  final VoidCallback onStop;
  final VoidCallback onInterrupt;

  @override
  Widget build(BuildContext context) {
    if (status == ProcessStatus.starting) {
      return _SendButton(onSend: onSend, enabled: false);
    }
    if (status != ProcessStatus.idle && !hasInputText) {
      return _StopButton(onInterrupt: onInterrupt, onStop: onStop);
    }
    final busy = status != ProcessStatus.idle;
    return _SendButton(
      onSend: onSend,
      onLongPress: busy && hasInputText ? onSendLongPress : null,
      delivery: busy ? busySendDelivery : null,
      enabled: hasInputText,
    );
  }
}

class _StopButton extends StatelessWidget {
  const _StopButton({required this.onInterrupt, required this.onStop});
  final VoidCallback onInterrupt;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    return ShortcutTooltip(
      message: l.tapInterruptHoldStop,
      shortcutId: 'stop_generation',
      child: Material(
        color: cs.error,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          key: const ValueKey('stop_button'),
          onTap: onInterrupt,
          onLongPress: onStop,
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(Icons.stop_rounded, color: cs.onError, size: 20),
          ),
        ),
      ),
    );
  }
}

class _VoiceButton extends StatelessWidget {
  const _VoiceButton({required this.isRecording, required this.onTap});
  final bool isRecording;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    return _ComposerToolbarButton(
      tooltip: isRecording ? l.tooltipStopRecording : l.tooltipVoiceInput,
      inkWellKey: const ValueKey('voice_button'),
      onTap: onTap,
      backgroundColor: isRecording ? cs.error : null,
      child: Icon(
        isRecording ? Icons.stop : Icons.mic,
        size: 18,
        color: isRecording ? cs.onError : cs.onSurfaceVariant,
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  const _SendButton({
    required this.onSend,
    this.onLongPress,
    this.delivery,
    this.enabled = true,
  });
  final VoidCallback onSend;
  final VoidCallback? onLongPress;
  final InputDelivery? delivery;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    return Opacity(
      opacity: enabled ? 1.0 : 0.36,
      child: DecoratedBox(
        decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
        child: ShortcutTooltip(
          message: switch (delivery) {
            InputDelivery.steer => l.sendAsSteer,
            InputDelivery.queue => l.sendAsQueue,
            null => l.tooltipSendMessage,
          },
          shortcutId: delivery == null ? 'send_message' : null,
          child: IconButton(
            key: const ValueKey('send_button'),
            onPressed: enabled ? onSend : null,
            onLongPress: enabled ? onLongPress : null,
            icon: Icon(
              switch (delivery) {
                InputDelivery.steer => Icons.subdirectory_arrow_left,
                InputDelivery.queue => Icons.schedule_send_outlined,
                null => Icons.arrow_upward,
              },
              color: cs.onPrimary,
              size: 20,
            ),
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            padding: EdgeInsets.zero,
          ),
        ),
      ),
    );
  }
}

/// The composer actions in the iPhone Duo control strip: voice input as a
/// secondary control, and below it the primary one (stop while a turn runs
/// and nothing is typed, otherwise send, disabled until there is text). Keeps
/// the keys of the inline buttons.
class _StripPrimaryAction extends StatelessWidget {
  const _StripPrimaryAction({
    required this.status,
    required this.hasInputText,
    required this.isVoiceAvailable,
    required this.isRecording,
    required this.onSend,
    this.onSendLongPress,
    this.busySendDelivery,
    required this.onStop,
    required this.onInterrupt,
    required this.onToggleVoice,
  });

  final ProcessStatus status;
  final bool hasInputText;
  final bool isVoiceAvailable;
  final bool isRecording;
  final VoidCallback onSend;
  final VoidCallback? onSendLongPress;
  final InputDelivery? busySendDelivery;
  final VoidCallback onStop;
  final VoidCallback onInterrupt;
  final VoidCallback onToggleVoice;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context);
    final starting = status == ProcessStatus.starting;
    final busy = status != ProcessStatus.idle;

    final Widget primary;
    if (!starting && busy && !hasInputText) {
      primary = DuoStripPrimaryButton(
        key: const ValueKey('stop_button'),
        tooltip: l.tapInterruptHoldStop,
        shortcutId: 'stop_generation',
        onPressed: onInterrupt,
        onLongPress: onStop,
        backgroundColor: cs.error,
        foregroundColor: cs.onError,
        icon: const Icon(Icons.stop_rounded),
      );
    } else {
      final delivery = busy ? busySendDelivery : null;
      final enabled = hasInputText && !starting;
      primary = DuoStripPrimaryButton(
        key: const ValueKey('send_button'),
        tooltip: switch (delivery) {
          InputDelivery.steer => l.sendAsSteer,
          InputDelivery.queue => l.sendAsQueue,
          null => l.tooltipSendMessage,
        },
        shortcutId: delivery == null ? 'send_message' : null,
        onPressed: enabled ? onSend : null,
        onLongPress: busy && enabled ? onSendLongPress : null,
        icon: Icon(switch (delivery) {
          InputDelivery.steer => Icons.subdirectory_arrow_left,
          InputDelivery.queue => Icons.schedule_send_outlined,
          null => Icons.arrow_upward,
        }),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isVoiceAvailable)
          DuoStripSlotItem(
            // Plain like the strip's other tools; only recording stands out.
            child: IconButton(
              key: const ValueKey('voice_button'),
              tooltip: isRecording
                  ? l.tooltipStopRecording
                  : l.tooltipVoiceInput,
              onPressed: onToggleVoice,
              style: isRecording
                  ? IconButton.styleFrom(
                      backgroundColor: cs.error,
                      foregroundColor: cs.onError,
                    )
                  : null,
              icon: Icon(isRecording ? Icons.stop : Icons.mic),
            ),
          ),
        DuoStripSlotItem(primary: true, child: primary),
      ],
    );
  }
}
