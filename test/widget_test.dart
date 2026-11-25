import 'package:flutter_test/flutter_test.dart';
import 'package:drift/main.dart';

void main() {
  testWidgets('DriftApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const DriftApp());
    expect(find.byType(DriftApp), findsOneWidget);
  });
}
