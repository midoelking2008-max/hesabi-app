import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hesabi/main.dart';

void main() {
  testWidgets('Hesabi app launches login screen', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const HesabiApp());
    await tester.pumpAndSettle();
    expect(find.text('حساباتي'), findsOneWidget);
  });
}
