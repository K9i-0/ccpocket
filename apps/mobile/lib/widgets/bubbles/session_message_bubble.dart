import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_theme.dart';
import '../../theme/provider_style.dart';
import '../../utils/session_message.dart';

/// Messages another agent session sent to this one, in place of the user
/// bubble their text would otherwise be. One card per message.
class SessionMessageBubble extends StatelessWidget {
  final List<SessionMessage> messages;

  /// Opens the sending session. Null when the screen cannot navigate.
  final void Function(SessionMessage message)? onOpenSender;

  const SessionMessageBubble({
    super.key,
    required this.messages,
    this.onOpenSender,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      // On the agents' side: these are not what the user wrote.
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, message) in messages.indexed)
          _SessionMessageCard(
            // Two messages of one sender may arrive together.
            key: ValueKey('session_message_bubble_$index'),
            message: message,
            onOpenSender: onOpenSender == null
                ? null
                : () => onOpenSender!(message),
          ),
      ],
    );
  }
}

class _SessionMessageCard extends StatefulWidget {
  final SessionMessage message;
  final VoidCallback? onOpenSender;

  const _SessionMessageCard({
    super.key,
    required this.message,
    this.onOpenSender,
  });

  @override
  State<_SessionMessageCard> createState() => _SessionMessageCardState();
}

class _SessionMessageCardState extends State<_SessionMessageCard> {
  /// Lines shown before the card offers to expand.
  static const _collapsedLines = 8;
  bool _expanded = false;

  String _title(AppLocalizations l) {
    final name = widget.message.senderName;
    return switch (widget.message.kind) {
      SessionMessageKind.message => l.sessionMessageFrom(name),
      SessionMessageKind.notice => l.sessionMessageNoticeFrom(name),
      SessionMessageKind.reply => l.sessionMessageReplyFrom(name),
      SessionMessageKind.failure => l.sessionMessageFailureFrom(name),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final appColors = theme.extension<AppColors>()!;
    final message = widget.message;
    final provider = providerFromRaw(message.senderProvider);
    final style = providerStyleFor(context, provider);
    final failed = message.kind == SessionMessageKind.failure;
    final accent = failed ? theme.colorScheme.error : style.foreground;
    final long =
        '\n'.allMatches(message.body).length >= _collapsedLines ||
        message.body.length > 600;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(
          vertical: AppSpacing.bubbleMarginV,
          horizontal: AppSpacing.bubbleMarginH,
        ),
        constraints: BoxConstraints(
          maxWidth:
              MediaQuery.of(context).size.width *
              AppSpacing.maxBubbleWidthFraction,
        ),
        decoration: BoxDecoration(
          color: failed
              ? theme.colorScheme.errorContainer.withValues(alpha: 0.35)
              : style.background,
          borderRadius: AppSpacing.assistantBubbleBorderRadius,
          border: Border.all(
            color: failed
                ? theme.colorScheme.error.withValues(alpha: 0.3)
                : style.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              key: const ValueKey('session_message_sender'),
              onTap: widget.onOpenSender,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.bubblePaddingH,
                  AppSpacing.bubblePaddingV,
                  AppSpacing.bubblePaddingH,
                  6,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ProviderIcon(provider, size: 14, color: accent),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        _title(l),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (widget.onOpenSender != null) ...[
                      const SizedBox(width: 2),
                      Icon(
                        Icons.chevron_right,
                        size: 16,
                        color: accent,
                        semanticLabel: l.sessionMessageOpenSender,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.bubblePaddingH,
                0,
                AppSpacing.bubblePaddingH,
                AppSpacing.bubblePaddingV,
              ),
              child: SelectableText(
                message.body,
                key: const ValueKey('session_message_body'),
                maxLines: long && !_expanded ? _collapsedLines : null,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            if (long)
              InkWell(
                key: const ValueKey('session_message_expand'),
                onTap: () => setState(() => _expanded = !_expanded),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Center(
                    child: Icon(
                      _expanded ? Icons.expand_less : Icons.expand_more,
                      size: 18,
                      color: appColors.subtleText,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
