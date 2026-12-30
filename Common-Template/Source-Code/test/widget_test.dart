import 'package:flutter_test/flutter_test.dart';

import 'package:transitzone/app.dart';

void main() {
  testWidgets('App shell renders navigation', (tester) async {
    await tester.pumpWidget(const TransitzoneApp());
    expect(find.text('Transitzone'), findsOneWidget);
    expect(find.text('New Delivery'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
  });
}
