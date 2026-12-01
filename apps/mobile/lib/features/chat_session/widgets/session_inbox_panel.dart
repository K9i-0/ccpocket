import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/messages.dart';
import '../../../providers/bridge_cubits.dart';
import '../../../services/bridge_service.dart';
import '../../../theme/provider_style.dart';
import '../../../utils/session_message.dart';

/// The messages from other agent sessions that wait for [sessionId], above
/// the composer. Nothing is shown when none wait. Bound to the running
/// sessions the Bridge reports. See docs/session-messaging.md.
class SessionInboxPanel extends StatelessWidget {
  const SessionInboxPanel({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context) {
    SessionInbox? inbox;
    for (final session
        in context.watch<ActiveSessionsCubit?>()?.state ??
            const <SessionInfo>[]) {
      if (session.id == sessionId) inbox = session.sessionInbox;
    }
    if (inbox == null) return const SizedBox.shrink();
    void discard([String? itemId]) => context.read<BridgeService>().send(
      ClientMessage.discardSessionMessages(
        sessionId: sessionId,
        itemId: itemId,
      ),
    );
    return SessionInboxBar(
      inbox: inbox,
      onOpen: () => showSessionInboxSheet(
        context,
        sessionId: sessionId,
        onDiscard: discard,
      ),
      onDiscardAll: discard,
    );
  }
}

/// One line saying how many messages wait and why, with the first sender.
class SessionInboxBar extends StatelessWidget {
  const SessionInboxBar({
    super.key,
    required this.inbox,
    required this.onOpen,
    required this.onDiscardAll,
  });

  final SessionInbox inbox;
  final VoidCallback onOpen;
  final VoidCallback onDiscardAll;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    return Material(
      key: const ValueKey('session_inbox_panel'),
      color: cs.surfaceContainerHighest,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          child: Row(
            children: [
              Icon(Icons.forum_outlined, size: 18, color: cs.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l.sessionInboxWaiting(inbox.items.length),
                      style: textTheme.labelMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      inbox.heldByLimit
                          ? l.sessionInboxHeldByLimit
                          : l.sessionInboxWaitingForIdle,
                      key: const ValueKey('session_inbox_reason'),
                      style: textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const ValueKey('session_inbox_open_button'),
                tooltip: l.sessionInboxOpen,
                icon: const Icon(Icons.expand_less, size: 20),
                onPressed: onOpen,
              ),
              IconButton(
                key: const ValueKey('session_inbox_discard_all_button'),
                tooltip: l.sessionInboxDiscardAll,
                icon: const Icon(Icons.close, size: 20),
                onPressed: onDiscardAll,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The waiting messages, each with its sender and a way to drop it. Follows
/// the session list, so it empties as messages are delivered or dropped.
Future<void> showSessionInboxSheet(
  BuildContext context, {
  required String sessionId,
  required void Function([String? itemId]) onDiscard,
}) {
  final sessions = context.read<ActiveSessionsCubit?>();
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      Widget build(List<SessionInfo> state) {
        SessionInbox? inbox;
        for (final session in state) {
          if (session.id == sessionId) inbox = session.sessionInbox;
        }
        return SessionInboxList(
          items: inbox?.items ?? const [],
          onDiscard: (id) => onDiscard(id),
          onDiscardAll: () {
            onDiscard();
            Navigator.pop(sheetContext);
          },
        );
      }

      if (sessions == null) return build(const []);
      return BlocBuilder<ActiveSessionsCubit, List<SessionInfo>>(
        bloc: sessions,
        builder: (_, state) => build(state),
      );
    },
  );
}

class SessionInboxList extends StatelessWidget {
  const SessionInboxList({
    super.key,
    required this.items,
    required this.onDiscard,
    required this.onDiscardAll,
  });

  final List<SessionInboxItem> items;
  final void Function(String itemId) onDiscard;
  final VoidCallback onDiscardAll;

  String _title(AppLocalizations l, SessionInboxItem item) {
    final name = item.senderName;
    return switch (SessionMessageKind.values.asNameMap()[item.kind]) {
      SessionMessageKind.notice => l.sessionMessageNoticeFrom(name),
      SessionMessageKind.reply => l.sessionMessageReplyFrom(name),
      SessionMessageKind.failure => l.sessionMessageFailureFrom(name),
      _ => l.sessionMessageFrom(name),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l.sessionInboxSheetTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (items.isNotEmpty)
                  TextButton(
                    key: const ValueKey('session_inbox_sheet_discard_all'),
                    onPressed: onDiscardAll,
                    child: Text(l.sessionInboxDiscardAll),
                  ),
              ],
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final (index, item) in items.indexed)
                  ListTile(
                    key: ValueKey('session_inbox_item_$index'),
                    leading: ProviderIcon(
                      providerFromRaw(item.senderProvider),
                      size: 18,
                      color: providerStyleFor(
                        context,
                        providerFromRaw(item.senderProvider),
                      ).foreground,
                    ),
                    title: Text(
                      _title(l, item),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      item.preview,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      key: ValueKey('session_inbox_item_discard_$index'),
                      tooltip: l.sessionInboxDiscard,
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () => onDiscard(item.id),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
