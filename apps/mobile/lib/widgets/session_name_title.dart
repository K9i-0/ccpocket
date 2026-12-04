import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../l10n/app_localizations.dart';
import '../models/messages.dart';
import '../services/bridge_service.dart';
import '../theme/app_theme.dart';
import 'rename_session_dialog.dart';

/// Tappable session title in the AppBar: the session name with the project
/// name below it. An unnamed session says so, like its card in the list.
/// Tap to rename via dialog. The tool shows as a mark in the mode bar, not in
/// the title's colour.
class SessionNameTitle extends StatelessWidget {
  final String sessionId;
  final String? projectPath;
  final SessionWorkspaceInfo? workspace;
  final Provider provider;

  const SessionNameTitle({
    super.key,
    required this.sessionId,
    required this.provider,
    this.projectPath,
    this.workspace,
  });

  @override
  Widget build(BuildContext context) {
    final bridge = context.read<BridgeService>();
    return StreamBuilder<ProjectsMessage>(
      stream: bridge.projectsStream,
      initialData: bridge.projectsState,
      builder: (context, projectsSnapshot) => StreamBuilder<List<SessionInfo>>(
        stream: bridge.sessionList,
        initialData: bridge.sessions,
        builder: (context, sessionsSnapshot) {
          final sessions = sessionsSnapshot.data ?? [];
          final session = sessions.where((s) => s.id == sessionId).firstOrNull;
          final name = session?.name;
          final effectiveWorkspace = session?.workspace ?? workspace;
          final currentProjectName = projectsSnapshot.data?.projects
              .where((project) => project.id == effectiveWorkspace?.projectId)
              .firstOrNull
              ?.name;
          final projectName = currentProjectName?.isNotEmpty == true
              ? currentProjectName!
              : effectiveWorkspace?.projectName;
          final fallback = projectName?.isNotEmpty == true
              ? projectName!
              : pathBasename(projectPath ?? '');

          final hasName = name != null && name.isNotEmpty;
          final theme = Theme.of(context);

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () async {
              final newName = await showRenameSessionDialog(
                context,
                currentName: name,
              );
              if (newName == null || !context.mounted) return;
              bridge.renameSession(
                sessionId: sessionId,
                name: newName.isEmpty ? null : newName,
              );
            },
            // Two lines must fit the 52px macOS toolbar, so large text
            // settings only grow them a little.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasName
                        ? name
                        : AppLocalizations.of(context).unnamedSession,
                    key: const ValueKey('session_title_name'),
                    style: hasName
                        ? const TextStyle(fontSize: 14, height: 1.2)
                        // Dimmed like an unnamed session card.
                        : TextStyle(
                            fontSize: 14,
                            height: 1.2,
                            fontWeight: FontWeight.w400,
                            color:
                                theme.extension<AppColors>()?.subtleText ??
                                theme.colorScheme.onSurfaceVariant.withValues(
                                  alpha: 0.65,
                                ),
                          ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (fallback.isNotEmpty)
                    Text(
                      fallback,
                      key: const ValueKey('session_title_project_name'),
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.2,
                        fontWeight: FontWeight.w400,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
