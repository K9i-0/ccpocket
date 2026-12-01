import 'package:material_ui/material_ui.dart';

import '../models/messages.dart';
import '../theme/provider_style.dart';
import '../widgets/slash_command_sheet.dart';

/// `@` completions for the other agent sessions running in the same project
/// as [currentSessionId], for naming one in a prompt.
///
/// A mention is plain text: the agent reads it and addresses the session
/// with its own `send_message` tool, which resolves names and ids (and
/// "all") on the Bridge. See docs/session-messaging.md.
List<SlashCommand> sessionMentionCandidates({
  required List<SessionInfo> sessions,
  required String currentSessionId,
  required String allDescription,
}) {
  SessionInfo? current;
  for (final session in sessions) {
    if (session.id == currentSessionId) current = session;
  }
  if (current == null) return const [];
  final roots = _projectRoots(current).toSet();
  final peers = [
    for (final session in sessions)
      if (session.id != currentSessionId &&
          _projectRoots(session).any(roots.contains))
        session,
  ];
  if (peers.isEmpty) return const [];

  final labelCounts = <String, int>{};
  for (final peer in peers) {
    final label = sessionMentionLabel(peer).toLowerCase();
    labelCounts[label] = (labelCounts[label] ?? 0) + 1;
  }
  return [
    SlashCommand(
      command: '@all',
      description: allDescription,
      icon: Icons.groups_outlined,
    ),
    for (final peer in peers)
      SlashCommand(
        // Two sessions with one name are told apart by the id the Bridge
        // also accepts.
        command: labelCounts[sessionMentionLabel(peer).toLowerCase()]! > 1
            ? '@${sessionMentionLabel(peer)} (${peer.id})'
            : '@${sessionMentionLabel(peer)}',
        description: [
          providerFromRaw(peer.provider).label,
          if (peer.lastMessage.trim().isNotEmpty)
            peer.lastMessage.trim().replaceAll('\n', ' '),
        ].join(' · '),
        icon: Icons.forum_outlined,
      ),
  ];
}

/// Name a session is addressed by. The Bridge uses the same fallback for
/// sessions without a name.
String sessionMentionLabel(SessionInfo session) {
  final name = session.name?.trim() ?? '';
  if (name.isNotEmpty) return name;
  return '${providerFromRaw(session.provider).value}-${session.id}';
}

/// Candidates whose name contains [query] (the text typed after `@`).
List<SlashCommand> filterSessionMentions(
  List<SlashCommand> candidates,
  String query,
) {
  final q = query.toLowerCase().trim();
  if (q.isEmpty) return candidates;
  return [
    for (final candidate in candidates)
      if (candidate.command.toLowerCase().contains(q)) candidate,
  ];
}

List<String> _projectRoots(SessionInfo session) {
  final roots = session.workspace?.rootPaths ?? const <String>[];
  return roots.isNotEmpty ? roots : [session.projectPath];
}
