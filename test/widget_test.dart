// Basic Flutter widget test for the Pilot Training Showcase app.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('Showcase app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PilotTrainingShowcase());

    // Verify that the showcase screen loads
    expect(find.text('Cinematic Immersion'), findsOneWidget);
    expect(find.text('1/10'), findsOneWidget);
  });
}
