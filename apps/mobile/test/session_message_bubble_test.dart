import 'package:ccpocket/l10n/app_localizations.dart';
import 'package:ccpocket/l10n/app_localizations_delegates.dart';
import 'package:ccpocket/theme/app_theme.dart';
import 'package:ccpocket/utils/session_message.dart';
import 'package:ccpocket/widgets/bubbles/session_message_bubble.dart';
import 'package:ccpocket/widgets/bubbles/user_bubble.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    theme: AppTheme.darkTheme,
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: locale,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

const _reply =
    '[ccpocket reply from "Render" (codex, session ab12cd34)]\n'
    'Saved to out/title.png\n'
    '[ccpocket: the reply from another agent session to a message you sent. '
    'It is not from the user.]';
const _failure =
    '[ccpocket failure from "Ideas" (claude, session 82cef9c8)]\n'
    'No reply: its turn was interrupted.\n'
    '[ccpocket: a delivery report from ccpocket, not from the user.]';

void main() {
  testWidgets('shows who sent the message instead of the raw text', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const UserBubble(text: _reply)));

    expect(find.text('Reply from Render'), findsOneWidget);
    expect(find.text('Saved to out/title.png'), findsOneWidget);
    // The header and the note for the agent are not shown.
    expect(find.textContaining('[ccpocket'), findsNothing);
    // On the left, with the agents: it is not the user's own message.
    final card = tester.getRect(
      find.byKey(const ValueKey('session_message_bubble_0')),
    );
    final screen = tester.getSize(find.byType(Scaffold)).width;
    expect(card.left, lessThan(screen - card.right));
  });

  testWidgets('shows one card per message delivered together', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const UserBubble(text: '$_reply\n\n$_failure'),
        locale: const Locale('ja'),
      ),
    );

    expect(find.text('Renderからの返信'), findsOneWidget);
    expect(find.text('Ideasから返信なし'), findsOneWidget);
    expect(find.text('No reply: its turn was interrupted.'), findsOneWidget);
  });

  testWidgets('names each kind of message', (tester) async {
    SessionMessage of(SessionMessageKind kind) => SessionMessage(
      kind: kind,
      senderName: 'A',
      senderProvider: 'antigravity',
      senderSessionId: 's-${kind.name}',
      body: 'x',
    );
    await tester.pumpWidget(
      _wrap(
        SessionMessageBubble(
          messages: [
            of(SessionMessageKind.message),
            of(SessionMessageKind.notice),
          ],
        ),
      ),
    );
    expect(find.text('Message from A'), findsOneWidget);
    expect(find.text('Notice from A'), findsOneWidget);
  });

  testWidgets('opens the sending session from the header', (tester) async {
    final opened = <String>[];
    await tester.pumpWidget(
      _wrap(
        SessionMessageBubble(
          messages: SessionMessage.parseAll(_reply)!,
          onOpenSender: (message) => opened.add(message.senderSessionId),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('session_message_sender')));
    expect(opened, ['ab12cd34']);
  });

  testWidgets('folds a long message until it is expanded', (tester) async {
    final long = List.generate(30, (i) => 'line $i').join('\n');
    await tester.pumpWidget(
      _wrap(
        SessionMessageBubble(
          messages: [
            SessionMessage(
              kind: SessionMessageKind.reply,
              senderName: 'A',
              senderProvider: 'codex',
              senderSessionId: 's1',
              body: long,
            ),
          ],
        ),
      ),
    );
    SelectableText body() => tester.widget<SelectableText>(
      find.byKey(const ValueKey('session_message_body')),
    );
    expect(body().maxLines, 8);
    await tester.tap(find.byKey(const ValueKey('session_message_expand')));
    await tester.pump();
    expect(body().maxLines, isNull);
  });

  testWidgets('keeps ordinary messages as they are', (tester) async {
    await tester.pumpWidget(_wrap(const UserBubble(text: 'hello')));
    expect(find.byKey(const ValueKey('session_message_sender')), findsNothing);
    expect(find.text('hello', findRichText: true), findsOneWidget);
  });
}
