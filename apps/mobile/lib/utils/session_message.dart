/// How a message from another agent session relates to this one.
enum SessionMessageKind {
  /// The other session asks for something and gets this turn's answer back.
  message,

  /// The other session tells something and expects no answer.
  notice,

  /// The answer to a message this session sent.
  reply,

  /// The Bridge reports that no answer will come.
  failure,
}

/// One message another agent session sent to this one through the Bridge.
///
/// The Bridge writes it as the text of a user message, and that text is all
/// a reloaded history keeps, so it is read back from the format here. The
/// format is produced by `formatSessionMessage` in
/// `packages/bridge/src/session-messaging.ts`; change both together.
/// See docs/session-messaging.md.
class SessionMessage {
  final SessionMessageKind kind;

  /// Name of the sending session.
  final String senderName;

  /// Wire value of the sender's agent (`claude`, `codex`, `antigravity`).
  final String senderProvider;

  /// Bridge id of the sending session.
  final String senderSessionId;
  final String body;

  const SessionMessage({
    required this.kind,
    required this.senderName,
    required this.senderProvider,
    required this.senderSessionId,
    required this.body,
  });

  static const _prefix = '[ccpocket ';

  // Header line, body, and the footer line addressed to the receiving agent.
  static final _block = RegExp(
    r'\[ccpocket (message|notice|reply|failure) from "([^"\]\n]*)" '
    r'\(([a-z]+), session ([A-Za-z0-9-]+)\)\]\n'
    r'([\s\S]*?)\n'
    r'\[ccpocket: [^\n]*\](?:\n\n(?=\[ccpocket )|$)',
  );

  /// The messages in [text], or null when it is not written by the Bridge
  /// for session messaging. Several messages delivered in one turn come as
  /// blocks separated by an empty line.
  static List<SessionMessage>? parseAll(String text) {
    if (!text.startsWith(_prefix)) return null;
    final messages = <SessionMessage>[];
    var offset = 0;
    while (offset < text.length) {
      final match = _block.matchAsPrefix(text, offset);
      if (match == null) return null;
      messages.add(
        SessionMessage(
          kind: SessionMessageKind.values.byName(match.group(1)!),
          senderName: match.group(2)!,
          senderProvider: match.group(3)!,
          senderSessionId: match.group(4)!,
          body: match.group(5)!,
        ),
      );
      offset = match.end;
    }
    return messages.isEmpty ? null : messages;
  }
}
