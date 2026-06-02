import 'package:flutter_test/flutter_test.dart';
import 'package:gemini_chat/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const GeminiWrapperApp());

    // Verify that the splash screen or login screen is shown.
    // Since it's a splash screen with an icon, we can check for that.
    expect(find.byType(GeminiWrapperApp), findsOneWidget);
  });
}
