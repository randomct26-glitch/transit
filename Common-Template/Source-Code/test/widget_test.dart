import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:transitzone/app.dart';
import 'package:transitzone/services/auth_controller.dart';
import 'package:transitzone/screens/admin_personnel_screen.dart';
import 'package:transitzone/screens/delivery_map_screen.dart';

void main() {
  testWidgets('App shell renders navigation', (tester) async {
    await tester.pumpWidget(TransitzoneApp(auth: AuthController()));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  test('Preview roles are assigned and authenticated', () {
    final deliveryAuth = AuthController();
    deliveryAuth.signInForPreview('delivery');

    expect(deliveryAuth.isAuthenticated, isTrue);
    expect(deliveryAuth.role, 'delivery');

    final adminAuth = AuthController();
    adminAuth.signInForPreview('admin');

    expect(adminAuth.isAuthenticated, isTrue);
    expect(adminAuth.role, 'admin');
  });

  testWidgets('Personnel management opens the add form', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AdminPersonnelScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Delivery personnel'), findsOneWidget);
    await tester.tap(find.text('Add delivery person'));
    await tester.pumpAndSettle();

    expect(find.text('Add delivery person'), findsWidgets);
    expect(find.text('Full name'), findsOneWidget);
    expect(find.text('Assigned area'), findsOneWidget);
  });

  testWidgets('Delivery map opens with mapped and missing stops', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DeliveryMapScreen(adminView: true),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('All delivery map'), findsOneWidget);
    expect(find.textContaining('4 mapped stops'), findsOneWidget);
    expect(find.textContaining('1 missing coordinates'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('delivery-marker-#1024')));
    await tester.pumpAndSettle();

    expect(find.text('Aarav Mehta'), findsOneWidget);
    expect(find.text('Open in Google Maps'), findsOneWidget);
  });
}
