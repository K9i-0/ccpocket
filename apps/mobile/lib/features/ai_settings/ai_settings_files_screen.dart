import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../models/messages.dart';
import '../../services/bridge_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/file_type_icon.dart';
import '../file_editor/file_editor_screen.dart';
import 'state/ai_settings_files_cubit.dart';
import 'state/ai_settings_files_state.dart';

/// Opens the list of global AI settings files of the connected Bridge.
///
/// A wide window gets a dialog, a phone a full page.
Future<void> showAiSettingsFiles(
  BuildContext context, {
  required BridgeService bridge,
}) {
  Widget screen(BuildContext _) => BlocProvider(
    create: (_) => AiSettingsFilesCubit(bridge: bridge),
    child: AiSettingsFilesScreen(bridge: bridge),
  );
  if (MediaQuery.sizeOf(context).width >= 720) {
    return showDialog<void>(
      context: context,
      useRootNavigator: true,
      builder: (context) => Dialog(
        clipBehavior: Clip.antiAlias,
        insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560, maxHeight: 720),
          child: screen(context),
        ),
      ),
    );
  }
  return Navigator.of(
    context,
    rootNavigator: true,
  ).push(MaterialPageRoute<void>(fullscreenDialog: true, builder: screen));
}

/// Language used to color a settings file in the editor.
String? _languageOf(String path) {
  final name = path.split('/').last.toLowerCase();
  final extension = name.contains('.') ? name.split('.').last : '';
  return switch (extension) {
    'md' => 'markdown',
    'json' || 'jsonl' => 'json',
    'toml' => 'toml',
    'yaml' || 'yml' => 'yaml',
    'sh' || 'bash' || 'zsh' => 'bash',
    'py' => 'python',
    'js' || 'mjs' || 'cjs' => 'javascript',
    'ts' => 'typescript',
    _ => null,
  };
}

/// Global AI settings files, grouped by the folder they live in.
class AiSettingsFilesScreen extends StatelessWidget {
  final BridgeService bridge;

  const AiSettingsFilesScreen({super.key, required this.bridge});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          key: const ValueKey('ai_settings_files_close_button'),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          icon: const Icon(Icons.close),
        ),
        title: Text(l.aiSettingsFilesTitle),
        actions: [
          IconButton(
            key: const ValueKey('ai_settings_files_refresh_button'),
            onPressed: context.read<AiSettingsFilesCubit>().load,
            tooltip: MaterialLocalizations.of(context)
                .refreshIndicatorSemanticLabel,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: BlocBuilder<AiSettingsFilesCubit, AiSettingsFilesState>(
        builder: (context, state) {
          if (state.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          final failure = state.failure;
          if (failure != null) {
            return _AiSettingsFilesError(
              failure: failure,
              message: state.failureMessage,
              onRetry: context.read<AiSettingsFilesCubit>().load,
            );
          }
          if (state.roots.every((root) => root.files.isEmpty)) {
            return Center(
              key: const ValueKey('ai_settings_files_empty'),
              child: Text(l.aiSettingsFilesEmpty),
            );
          }
          return _AiSettingsFilesList(bridge: bridge, roots: state.roots);
        },
      ),
    );
  }
}

/// The folder a file is grouped under: a skill (`skills/review`) or one of the
/// other settings folders (`hooks`). Null for files directly in the root.
String? _groupOf(String file) {
  final segments = file.split('/');
  if (segments.length < 2) return null;
  if (segments.first == 'skills' && segments.length > 2) {
    return '${segments[0]}/${segments[1]}';
  }
  return segments.first;
}

class _AiSettingsFilesList extends StatefulWidget {
  final BridgeService bridge;
  final List<AiSettingsRoot> roots;

  const _AiSettingsFilesList({required this.bridge, required this.roots});

  @override
  State<_AiSettingsFilesList> createState() => _AiSettingsFilesListState();
}

class _AiSettingsFilesListState extends State<_AiSettingsFilesList> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final appColors = theme.extension<AppColors>()!;
    final caption = theme.textTheme.bodySmall?.copyWith(
      color: appColors.subtleText,
    );
    final query = _query.trim().toLowerCase();

    Widget tile(AiSettingsRoot root, String file, {String? under}) =>
        _AiSettingsFileTile(
          key: ValueKey('ai_settings_file_${root.id}_$file'),
          bridge: widget.bridge,
          root: root,
          file: file,
          under: under,
        );

    final children = <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: TextField(
          key: const ValueKey('ai_settings_files_filter'),
          onChanged: (value) => setState(() => _query = value),
          autocorrect: false,
          decoration: InputDecoration(
            isDense: true,
            prefixIcon: const Icon(Icons.search, size: 18),
            hintText: MaterialLocalizations.of(context).searchFieldLabel,
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
        child: Text(l.aiSettingsFilesHostNote, style: caption),
      ),
    ];

    for (final root in widget.roots) {
      final files = query.isEmpty
          ? root.files
          : [
              for (final file in root.files)
                if (file.toLowerCase().contains(query)) file,
            ];
      if (files.isEmpty) continue;
      children.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(
            root.path,
            key: ValueKey('ai_settings_root_${root.id}'),
            style: theme.textTheme.titleSmall?.copyWith(
              fontFamily: 'monospace',
            ),
          ),
        ),
      );
      if (query.isNotEmpty) {
        // A search shows its matches directly, with their full folder.
        children.addAll([for (final file in files) tile(root, file)]);
      } else {
        final groups = <String, List<String>>{};
        for (final file in files) {
          final group = _groupOf(file);
          if (group == null) {
            children.add(tile(root, file));
          } else {
            groups.putIfAbsent(group, () => []).add(file);
          }
        }
        for (final MapEntry(key: group, value: members) in groups.entries) {
          children.add(
            ExpansionTile(
              key: PageStorageKey('ai_settings_group_${root.id}_$group'),
              dense: true,
              shape: const Border(),
              collapsedShape: const Border(),
              leading: const Icon(Icons.folder_outlined, size: 18),
              title: Text(group),
              trailing: Text('${members.length}', style: caption),
              children: [
                for (final file in members) tile(root, file, under: group),
              ],
            ),
          );
        }
      }
      if (root.truncated) {
        children.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Text(l.aiSettingsFilesTruncated, style: caption),
          ),
        );
      }
    }

    return ListView(
      key: const ValueKey('ai_settings_files_list'),
      padding: const EdgeInsets.only(bottom: 24),
      children: children,
    );
  }
}

/// One settings file; opens it in the editor.
class _AiSettingsFileTile extends StatelessWidget {
  final BridgeService bridge;
  final AiSettingsRoot root;
  final String file;

  /// The group the tile sits in; only the folders below it are shown.
  final String? under;

  const _AiSettingsFileTile({
    super.key,
    required this.bridge,
    required this.root,
    required this.file,
    this.under,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.extension<AppColors>()!;
    final folder = file.contains('/')
        ? file.substring(0, file.lastIndexOf('/'))
        : '';
    final group = under;
    final shown = group != null && folder.startsWith(group)
        ? folder.substring(group.length).replaceFirst(RegExp('^/'), '')
        : folder;
    return ListTile(
      dense: true,
      leading: FileTypeIcon(path: file, size: 18),
      title: Text(file.split('/').last),
      subtitle: shown.isEmpty
          ? null
          : Text(
              shown,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: appColors.subtleText,
                fontFamily: 'monospace',
              ),
            ),
      onTap: () => showFileEditor(
        context,
        bridge: bridge,
        projectPath: root.path,
        filePath: file,
        language: _languageOf(file),
        aiSettings: true,
      ),
    );
  }
}

/// Explains why the list is unavailable. An older Bridge is reported here,
/// inside the screen that waits for the answer.
class _AiSettingsFilesError extends StatelessWidget {
  final AiSettingsFilesFailure failure;
  final String message;
  final VoidCallback onRetry;

  const _AiSettingsFilesError({
    required this.failure,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final (icon, title, body) = switch (failure) {
      AiSettingsFilesFailure.unsupported => (
        Icons.system_update_alt,
        l.githubErrorUnsupportedTitle,
        l.aiSettingsFilesUnsupportedBody,
      ),
      AiSettingsFilesFailure.disconnected => (
        Icons.cloud_off,
        l.aiSettingsFilesErrorTitle,
        l.aiSettingsFilesDisconnectedBody,
      ),
      AiSettingsFilesFailure.timeout => (
        Icons.cloud_off,
        l.aiSettingsFilesErrorTitle,
        l.githubErrorTimeoutBody,
      ),
      AiSettingsFilesFailure.failed => (
        Icons.error_outline,
        l.aiSettingsFilesErrorTitle,
        message,
      ),
    };
    return Center(
      child: SingleChildScrollView(
        key: ValueKey('ai_settings_files_error_${failure.name}'),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: colorScheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(
              title,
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
            if (failure != AiSettingsFilesFailure.unsupported) ...[
              const SizedBox(height: 16),
              FilledButton.tonal(
                key: const ValueKey('ai_settings_files_retry_button'),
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
