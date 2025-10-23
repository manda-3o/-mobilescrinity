import 'package:flutter_test/flutter_test.dart';
import 'package:scrinite/main.dart';

void main() {
  testWidgets('App starts and renders LoginScreen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Connexion'), findsOneWidget);
  });
}
