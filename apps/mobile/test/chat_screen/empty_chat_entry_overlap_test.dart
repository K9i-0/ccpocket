import 'package:ccpocket/models/messages.dart';
import 'package:ccpocket/widgets/bubbles/error_bubble.dart';
import 'package:ccpocket/widgets/bubbles/tip_chip.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/chat_test_helpers.dart';

/// The "Start from an Issue / PR" entry floats over the end of the message
/// list. Whatever the chat shows before the first user message must end
/// above it.
void main() {
  late MockBridgeService bridge;

  setUp(() => bridge = MockBridgeService());
  tearDown(() => bridge.dispose());

  final button = find.byKey(const ValueKey('empty_chat_github_button'));

  Future<void> pumpEmptyChat(
    WidgetTester tester, {
    required bool codex,
    required List<ServerMessage> before,
  }) async {
    await tester.pumpWidget(
      codex
          ? await buildTestCodexSessionScreen(
              bridge: bridge,
              projectPath: '/repo',
            )
          : await buildTestClaudeSessionScreen(
              bridge: bridge,
              projectPath: '/repo',
            ),
    );
    await pumpN(tester);
    await emitAndPump(tester, bridge, [
      SystemMessage(
        subtype: 'init',
        provider: codex ? 'codex' : 'claude',
        model: 'some-model',
        sandboxMode: 'workspace-write',
      ),
      ...before,
      const StatusMessage(status: ProcessStatus.idle),
    ]);
    await pumpN(tester);
  }

  for (final codex in [false, true]) {
    final name = codex ? 'Codex' : 'Claude';

    testWidgets('$name: a tip and an error end above the entry', (
      tester,
    ) async {
      await pumpEmptyChat(
        tester,
        codex: codex,
        before: const [
          SystemMessage(subtype: 'tip', tipCode: 'auto_mode_fallback_default'),
          ErrorMessage(message: 'Something went wrong'),
        ],
      );

      expect(button, findsOneWidget);
      final top = tester.getRect(button).top;
      expect(
        tester.getRect(find.byType(TipChip)).bottom,
        lessThanOrEqualTo(top),
      );
      expect(
        tester.getRect(find.byType(ErrorBubble)).bottom,
        lessThanOrEqualTo(top),
      );
    });

    testWidgets('$name: no session-start line, and no entry without git', (
      tester,
    ) async {
      await pumpEmptyChat(
        tester,
        codex: codex,
        before: const [
          SystemMessage(subtype: 'tip', tipCode: 'git_not_available'),
        ],
      );

      expect(find.text('Session started'), findsNothing);
      expect(find.byType(TipChip), findsOneWidget);
      expect(button, findsNothing);
    });
  }
}
