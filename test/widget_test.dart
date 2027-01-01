import 'package:flutter_test/flutter_test.dart';

import 'package:refood/main.dart';
import 'package:refood/views/auth/login_page.dart';

void main() {
  testWidgets('ReFoodApp renders LoginPage on startup', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ReFoodApp());

    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.text('ReFood'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}
