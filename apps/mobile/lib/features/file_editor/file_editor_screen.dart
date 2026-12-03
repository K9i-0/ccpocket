import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../services/bridge_service.dart';
import '../../theme/app_theme.dart';
import '../../theme/code_text_style.dart';
import '../../theme/markdown_style.dart' show highlightToTextSpans;
import 'state/file_editor_cubit.dart';
import 'state/file_editor_state.dart';

/// Opens [filePath] of [projectPath] for editing above everything else.
///
/// Completes with whether the file was saved at least once, so the caller
/// can reload what it shows. A wide window gets a dialog, a phone a full page.
Future<bool> showFileEditor(
  BuildContext context, {
  required BridgeService bridge,
  required String projectPath,
  required String filePath,
  String? language,
  bool aiSettings = false,
}) async {
  Widget editor(BuildContext _) => BlocProvider(
    create: (_) => FileEditorCubit(
      bridge: bridge,
      projectPath: projectPath,
      filePath: filePath,
      aiSettings: aiSettings,
    ),
    child: FileEditorScreen(filePath: filePath, language: language),
  );
  final size = MediaQuery.sizeOf(context);
  final bool? saved;
  if (size.width >= 720) {
    saved = await showDialog<bool>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: false,
      builder: (context) => Dialog(
        clipBehavior: Clip.antiAlias,
        insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: editor(context),
        ),
      ),
    );
  } else {
    saved = await Navigator.of(
      context,
      rootNavigator: true,
    ).push(MaterialPageRoute<bool>(fullscreenDialog: true, builder: editor));
  }
  return saved ?? false;
}

/// A plain text editor for one file: type, save, close.
class FileEditorScreen extends StatefulWidget {
  final String filePath;
  final String? language;

  const FileEditorScreen({super.key, required this.filePath, this.language});

  @override
  State<FileEditorScreen> createState() => _FileEditorScreenState();
}

class _FileEditorScreenState extends State<FileEditorScreen> {
  late final _HighlightingController _controller = _HighlightingController(
    language: widget.language,
  );
  final _focusNode = FocusNode();
  int _appliedLoadCount = 0;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  bool _isDirty(FileEditorState state) =>
      state.canEdit && _controller.text != state.baseText;

  void _save() {
    final cubit = context.read<FileEditorCubit>();
    if (!_isDirty(cubit.state)) return;
    cubit.save(_controller.text);
  }

  Future<void> _close() async {
    final cubit = context.read<FileEditorCubit>();
    final navigator = Navigator.of(context);
    if (_isDirty(cubit.state)) {
      final l = AppLocalizations.of(context);
      final discard = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          key: const ValueKey('file_editor_discard_dialog'),
          title: Text(l.fileEditorDiscardTitle),
          content: Text(l.fileEditorDiscardBody),
          actions: [
            TextButton(
              key: const ValueKey('file_editor_keep_editing_button'),
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l.cancel),
            ),
            TextButton(
              key: const ValueKey('file_editor_discard_button'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l.fileEditorDiscard),
            ),
          ],
        ),
      );
      if (discard != true || !mounted) return;
    }
    // A save whose answer was lost may still have been written.
    navigator.pop(cubit.state.saveAttempted);
  }

  Future<void> _resolveConflict() async {
    final cubit = context.read<FileEditorCubit>();
    final l = AppLocalizations.of(context);
    final choice = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        key: const ValueKey('file_editor_conflict_dialog'),
        title: Text(l.fileEditorConflictTitle),
        content: Text(l.fileEditorConflictBody),
        actions: [
          TextButton(
            key: const ValueKey('file_editor_conflict_cancel_button'),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l.cancel),
          ),
          TextButton(
            key: const ValueKey('file_editor_conflict_reload_button'),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.fileEditorReload),
          ),
          TextButton(
            key: const ValueKey('file_editor_conflict_overwrite_button'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.fileEditorOverwrite),
          ),
        ],
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case true:
        cubit.overwrite(_controller.text);
      case false:
        cubit.load();
      case null:
        cubit.dismissConflict();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final appColors = theme.extension<AppColors>()!;
    final fileName = widget.filePath.split('/').last;

    return BlocConsumer<FileEditorCubit, FileEditorState>(
      listenWhen: (previous, current) =>
          previous.loadCount != current.loadCount ||
          previous.conflictSha256 != current.conflictSha256,
      listener: (context, state) {
        if (state.loadCount != _appliedLoadCount) {
          // A (re)load replaces whatever was typed.
          _appliedLoadCount = state.loadCount;
          _controller.value = TextEditingValue(
            text: state.baseText ?? '',
            selection: const TextSelection.collapsed(offset: 0),
          );
        } else if (state.conflictSha256 != null) {
          _resolveConflict();
        }
      },
      builder: (context, state) {
        final loadFailure = state.loadFailure;
        final saveFailure = state.saveFailure;
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _close();
          },
          child: CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.keyS, meta: true): _save,
              const SingleActivator(LogicalKeyboardKey.keyS, control: true):
                  _save,
            },
            child: Scaffold(
              appBar: AppBar(
                automaticallyImplyLeading: false,
                leading: IconButton(
                  key: const ValueKey('file_editor_close_button'),
                  onPressed: _close,
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: const Icon(Icons.close),
                ),
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fileName,
                      style: theme.textTheme.titleMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (widget.filePath != fileName)
                      Text(
                        widget.filePath,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: appColors.subtleText,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
                actions: [
                  ListenableBuilder(
                    listenable: _controller,
                    builder: (context, _) => Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: FilledButton(
                        key: const ValueKey('file_editor_save_button'),
                        onPressed: _isDirty(state) && !state.saving
                            ? _save
                            : null,
                        child: state.saving
                            ? const SizedBox.square(
                                dimension: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(l.save),
                      ),
                    ),
                  ),
                ],
              ),
              body: Column(
                children: [
                  if (saveFailure != null)
                    MaterialBanner(
                      key: const ValueKey('file_editor_save_error'),
                      content: Text(
                        '${l.fileEditorSaveFailed}\n'
                        '${_failureBody(l, saveFailure)}',
                      ),
                      actions: [
                        TextButton(onPressed: _save, child: Text(l.retry)),
                      ],
                    ),
                  Expanded(
                    child: state.loading
                        ? const Center(child: CircularProgressIndicator())
                        : loadFailure != null
                        ? _FileEditorLoadError(
                            failure: loadFailure,
                            onRetry: context.read<FileEditorCubit>().load,
                          )
                        : _FileEditorField(
                            controller: _controller,
                            focusNode: _focusNode,
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The text being edited, in the code font.
class _FileEditorField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;

  const _FileEditorField({required this.controller, required this.focusNode});

  @override
  Widget build(BuildContext context) {
    final style = codeTextSettingsOf(context)
        .style(height: 1.5, color: Theme.of(context).colorScheme.onSurface);
    return TextField(
      key: const ValueKey('file_editor_field'),
      controller: controller,
      focusNode: focusNode,
      autofocus: true,
      expands: true,
      maxLines: null,
      textAlignVertical: TextAlignVertical.top,
      keyboardType: TextInputType.multiline,
      textCapitalization: TextCapitalization.none,
      autocorrect: false,
      enableSuggestions: false,
      smartDashesType: SmartDashesType.disabled,
      smartQuotesType: SmartQuotesType.disabled,
      spellCheckConfiguration: const SpellCheckConfiguration.disabled(),
      style: style,
      strutStyle: StrutStyle.fromTextStyle(style, forceStrutHeight: true),
      decoration: const InputDecoration(
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        filled: false,
        isCollapsed: true,
        contentPadding: EdgeInsets.fromLTRB(16, 12, 16, 24),
      ),
    );
  }
}

String _failureBody(AppLocalizations l, FileEditorFailure failure) =>
    switch (failure.kind) {
      FileEditorFailureKind.unsupported => l.fileEditorErrorUnsupportedBody,
      FileEditorFailureKind.notAllowed => l.fileEditorErrorNotAllowedBody,
      FileEditorFailureKind.readOnly => l.fileEditorErrorReadOnlyBody,
      FileEditorFailureKind.tooLarge => l.fileEditorErrorTooLargeBody,
      FileEditorFailureKind.notText => l.fileEditorErrorNotTextBody,
      FileEditorFailureKind.timeout ||
      FileEditorFailureKind.disconnected => l.githubErrorTimeoutBody,
      FileEditorFailureKind.failed => failure.message,
    };

/// Explains why the file cannot be edited. An older Bridge is reported here,
/// inside the screen that waits for the answer.
class _FileEditorLoadError extends StatelessWidget {
  final FileEditorFailure failure;
  final VoidCallback onRetry;

  const _FileEditorLoadError({required this.failure, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final unsupported = failure.kind == FileEditorFailureKind.unsupported;
    final canRetry = switch (failure.kind) {
      FileEditorFailureKind.timeout ||
      FileEditorFailureKind.disconnected ||
      FileEditorFailureKind.failed => true,
      _ => false,
    };
    final body = _failureBody(l, failure);
    return Center(
      child: SingleChildScrollView(
        key: ValueKey('file_editor_error_${failure.kind.name}'),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              unsupported ? Icons.system_update_alt : Icons.edit_off_outlined,
              size: 40,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              unsupported
                  ? l.githubErrorUnsupportedTitle
                  : l.fileEditorErrorTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            if (body.isNotEmpty) ...[
              const SizedBox(height: 8),
              SelectableText(
                body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (canRetry) ...[
              const SizedBox(height: 16),
              FilledButton.tonal(
                key: const ValueKey('file_editor_retry_button'),
                onPressed: onRetry,
                child: Text(l.retry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Colors the text by syntax while it is edited.
///
/// While the input method is composing, the plain rendering is used so the
/// composing underline stays exactly where the platform put it.
class _HighlightingController extends TextEditingController {
  final String? language;

  _HighlightingController({this.language});

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    if (style == null ||
        language == null ||
        (withComposing && value.isComposingRangeValid)) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }
    final spans = highlightToTextSpans(
      context: context,
      source: text,
      baseStyle: style,
      language: language,
    );
    final span = TextSpan(style: style, children: spans);
    // The editable must lay out exactly the text it holds.
    if (span.toPlainText() != text) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }
    return span;
  }
}
