import 'package:flutter_test/flutter_test.dart';
import 'package:mentor_app/main.dart';

void main() {
  testWidgets('Mentor app shows welcome text', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the welcome message appears on screen.
    expect(
      find.text("👋 Welcome! Ask me about your studies & skills."),
      findsOneWidget,
    );

    // Verify that the AppBar title is present.
    expect(find.text("Student Mentor"), findsOneWidget);
  });
}
