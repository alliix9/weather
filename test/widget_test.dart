import 'package:flutter_test/flutter_test.dart';
import 'package:weather/app.dart';

void main() {
  testWidgets('SkyCast App load test', (WidgetTester tester) async {
    await tester.pumpWidget(const SkyCastApp());
    expect(find.byType(SkyCastApp), findsOneWidget);
  });
}
