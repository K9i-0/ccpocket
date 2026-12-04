import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../models/messages.dart';
import '../../providers/bridge_cubits.dart';
import '../../router/open_running_session.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_theme.dart';
import '../../theme/provider_style.dart';
import '../../utils/session_mentions.dart';
import '../../utils/session_tools.dart';

/// A call of a session messaging tool: the message this agent sent to
/// another session, or a note that it looked at the other sessions, read
/// one of them, or postponed a reply.
class SessionToolCard extends StatefulWidget {
  final String name;
  final Map<String, dynamic> input;

  const SessionToolCard({super.key, required this.name, required this.input});

  @override
  State<SessionToolCard> createState() => _SessionToolCardState();
}

class _SessionToolCardState extends State<SessionToolCard> {
  static const _collapsedLines = 6;
  bool _expanded = false;

  /// The running session the message went to, when it can be told.
  SessionInfo? _recipient(BuildContext context, String to) {
    final wanted = to.trim().replaceFirst(RegExp(r'^@'), '');
    final trailingId = RegExp(r'\(([A-Za-z0-9-]+)\)\s*$')
        .firstMatch(wanted)
        ?.group(1);
    final sessions =
        context.read<ActiveSessionsCubit?>()?.state ?? const <SessionInfo>[];
    final byId = [
      for (final session in sessions)
        if (session.id == wanted || session.id == trailingId) session,
    ];
    if (byId.length == 1) return byId.single;
    final byName = [
      for (final session in sessions)
        if (sessionMentionLabel(session).toLowerCase() == wanted.toLowerCase())
          session,
    ];
    return byName.length == 1 ? byName.single : null;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final appColors = theme.extension<AppColors>()!;

    if (widget.name == sessionListToolName) {
      return _SessionToolLine(
        key: const ValueKey('session_list_tool'),
        icon: Icons.groups_outlined,
        text: l.sessionListChecked,
      );
    }
    if (widget.name == sessionReplyLaterToolName) {
      return _SessionToolLine(
        key: const ValueKey('session_reply_later_tool'),
        icon: Icons.schedule_send_outlined,
        text: l.sessionReplyPostponed,
      );
    }
    if (widget.name == sessionReadToolName) {
      final target = widget.input['session']?.toString() ?? '';
      final session = _recipient(context, target);
      return _SessionToolLine(
        key: const ValueKey('session_read_tool'),
        icon: Icons.visibility_outlined,
        text: l.sessionReadChecked(
          session == null
              ? target.trim().replaceFirst(RegExp(r'^@'), '')
              : sessionMentionLabel(session),
        ),
        onTap: session == null
            ? null
            : () => openRunningSession(
                context,
                sessionId: session.id,
                provider: providerFromRaw(session.provider).value,
              ),
      );
    }

    final to = widget.input['to']?.toString() ?? '';
    final message = widget.input['message']?.toString() ?? '';
    final recipient = _recipient(context, to);
    final name = recipient == null
        ? to.trim().replaceFirst(RegExp(r'^@'), '')
        : sessionMentionLabel(recipient);
    final accent = recipient == null
        ? theme.colorScheme.primary
        : providerStyleFor(
            context,
            providerFromRaw(recipient.provider),
          ).foreground;
    final long =
        '\n'.allMatches(message).length >= _collapsedLines ||
        message.length > 400;

    return Container(
      key: const ValueKey('session_send_tool'),
      margin: const EdgeInsets.symmetric(
        vertical: 4,
        horizontal: AppSpacing.bubbleMarginH,
      ),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: accent, width: 3)),
      ),
      padding: const EdgeInsets.only(left: 10, top: 2, bottom: 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            key: const ValueKey('session_send_recipient'),
            onTap: recipient == null
                ? null
                : () => openRunningSession(
                    context,
                    sessionId: recipient.id,
                    provider: providerFromRaw(recipient.provider).value,
                  ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.send_outlined, size: 14, color: accent),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    l.sessionSendTo(name),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (widget.input['expect_reply'] == false) ...[
                  const SizedBox(width: 8),
                  Text(
                    l.sessionSendNoReply,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: appColors.subtleText,
                    ),
                  ),
                ],
                if (recipient != null)
                  Icon(Icons.chevron_right, size: 16, color: accent),
              ],
            ),
          ),
          if (message.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4, right: 8),
              child: SelectableText(
                message,
                key: const ValueKey('session_send_body'),
                maxLines: long && !_expanded ? _collapsedLines : null,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
          if (long)
            InkWell(
              key: const ValueKey('session_send_expand'),
              onTap: () => setState(() => _expanded = !_expanded),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Icon(
                  _expanded ? Icons.expand_less : Icons.expand_more,
                  size: 18,
                  color: appColors.subtleText,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A call that needs no more than a note that it happened.
class _SessionToolLine extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback? onTap;

  const _SessionToolLine({
    super.key,
    required this.icon,
    required this.text,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.extension<AppColors>()!;
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 4,
        horizontal: AppSpacing.bubbleMarginH,
      ),
      child: InkWell(
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: appColors.subtleText),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: appColors.subtleText,
                ),
              ),
            ),
            if (onTap != null)
              Icon(Icons.chevron_right, size: 16, color: appColors.subtleText),
          ],
        ),
      ),
    );
  }
}
