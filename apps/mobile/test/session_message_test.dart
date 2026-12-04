import 'package:ccpocket/utils/session_message.dart';
import 'package:flutter_test/flutter_test.dart';

// The texts below are what `formatSessionMessage` in
// packages/bridge/src/session-messaging.ts produces (see its tests).
const _request =
    '[ccpocket message from "Video ideas" (codex, session ab12cd34)]\n'
    'Which scenes are ready?\n'
    '[ccpocket: sent by another agent session, not by the user. Your final '
    'message of this turn goes back to it as the reply, so answer there '
    'instead of calling send_message. If the answer has to wait for work '
    'that takes more turns and you have the reply_later tool, call it and '
    'send the answer when you have it.]';
const _reply =
    '[ccpocket reply from "claude-82cef9c8" (claude, session 82cef9c8)]\n'
    'Scene 1 and 3.\n\nScene 2 needs a new prompt.\n'
    '[ccpocket: the reply from another agent session to a message you sent. '
    'It is not from the user.]';
const _failure =
    '[ccpocket failure from "Render" (antigravity, session 9239b779)]\n'
    'No reply: its turn was interrupted.\n'
    '[ccpocket: a delivery report from ccpocket, not from the user.]';

void main() {
  test('reads a message that wants a reply', () {
    final messages = SessionMessage.parseAll(_request)!;
    expect(messages, hasLength(1));
    final message = messages.single;
    expect(message.kind, SessionMessageKind.message);
    expect(message.senderName, 'Video ideas');
    expect(message.senderProvider, 'codex');
    expect(message.senderSessionId, 'ab12cd34');
    expect(message.body, 'Which scenes are ready?');
  });

  test('keeps empty lines inside the body', () {
    final message = SessionMessage.parseAll(_reply)!.single;
    expect(message.kind, SessionMessageKind.reply);
    expect(message.body, 'Scene 1 and 3.\n\nScene 2 needs a new prompt.');
  });

  test('reads several messages delivered in one turn', () {
    final messages = SessionMessage.parseAll('$_reply\n\n$_failure')!;
    expect(messages.map((m) => m.kind), [
      SessionMessageKind.reply,
      SessionMessageKind.failure,
    ]);
    expect(messages.last.senderName, 'Render');
    expect(messages.last.body, 'No reply: its turn was interrupted.');
  });

  test('leaves ordinary user text alone', () {
    expect(SessionMessage.parseAll('hello'), isNull);
    expect(
      SessionMessage.parseAll('[ccpocket handoff: Claude → Codex]\nnote'),
      isNull,
    );
    // A header the user typed, without the Bridge's footer.
    expect(
      SessionMessage.parseAll(
        '[ccpocket message from "a" (codex, session s1)]\nhi',
      ),
      isNull,
    );
    // Trailing text after the last block is not the Bridge's format either.
    expect(SessionMessage.parseAll('$_request\nmore'), isNull);
  });
}
