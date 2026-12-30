import 'package:flutter_test/flutter_test.dart';

import 'package:transitzone/app.dart';
import 'package:transitzone/services/auth_controller.dart';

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
}
