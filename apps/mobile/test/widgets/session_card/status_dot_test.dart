import 'package:ccpocket/theme/app_theme.dart';
import 'package:ccpocket/widgets/session_card/status_dot.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _pulseValue(WidgetTester tester) {
  final state = tester.state(find.byType(SessionStatusDot));
  // ignore: avoid_dynamic_calls
  return (state as dynamic).dotOpacity as double;
}

Widget _wrap(bool animate) => MaterialApp(
  theme: AppTheme.darkTheme,
  home: Scaffold(
    body: SessionStatusDot(color: Colors.grey, animate: animate),
  ),
);

void main() {
  testWidgets('idle dot built without animation rests at full opacity', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(false));
    expect(_pulseValue(tester), 1.0);
  });

  testWidgets('dot that stops animating rests at full opacity', (tester) async {
    await tester.pumpWidget(_wrap(true));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpWidget(_wrap(false));
    expect(_pulseValue(tester), 1.0);
  });
}
