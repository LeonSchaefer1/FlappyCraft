import 'package:flutter_test/flutter_test.dart';
import 'package:flappycraft/main.dart';

void main() {
  testWidgets('FlappyCraft app starts', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const FlappyCraftApp());

    // Verify start screen is shown
    expect(find.text('FLAPPYCRAFT'), findsOneWidget);
    expect(find.text('TAP TO START'), findsOneWidget);
  });
}
