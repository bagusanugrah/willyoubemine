import 'package:flutter_test/flutter_test.dart';
import 'package:admin_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const WillYouBeMineAdminApp());
    expect(find.text('Autentikasi Admin'), findsOneWidget);
  });
}
