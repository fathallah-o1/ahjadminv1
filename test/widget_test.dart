import 'package:flutter_test/flutter_test.dart';
import 'package:ahjezli_admin/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const AhjezliAdminApp());
    await tester.pumpAndSettle();

    // فقط نتأكد أن التطبيق اشتغل بدون كراش
    expect(find.byType(AhjezliAdminApp), findsOneWidget);
  });
}
