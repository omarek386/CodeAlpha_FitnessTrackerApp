import 'package:flutter_test/flutter_test.dart';
import 'package:code_alpha_fitness_tracker_app/main.dart';

void main() {
  testWidgets('Dashboard smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Verify that the Aura Fitness header is displayed
    expect(find.text('AURA FITNESS'), findsOneWidget);
  });
}
