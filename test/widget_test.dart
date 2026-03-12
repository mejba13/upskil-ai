import 'package:flutter_test/flutter_test.dart';
import 'package:upskil_ai/main.dart';

void main() {
  testWidgets('Placeholder app renders', (WidgetTester tester) async {
    await tester.pumpWidget(const PlaceholderApp());
    expect(find.text('Upskil AI — Sprint 1-2'), findsOneWidget);
  });
}
