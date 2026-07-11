import 'package:flutter_test/flutter_test.dart';

import 'package:uber_analytics/main.dart';

void main() {
  testWidgets('App abre na tela Hoje', (WidgetTester tester) async {
    await tester.pumpWidget(const UberAnalyticsApp());
    await tester.pumpAndSettle();

    expect(find.text('Hoje'), findsWidgets);
  });
}
