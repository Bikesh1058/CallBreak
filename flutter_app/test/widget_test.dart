import 'package:call_break_pro/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Lobby screen renders Call Break title', (WidgetTester tester) async {
    await tester.pumpWidget(const CallBreakProApp());
    expect(find.text('CALL BREAK'), findsOneWidget);
  });
}
