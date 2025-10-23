import 'package:flutter_test/flutter_test.dart';
import 'package:scrinite/presentation/screens/auth/login_screen.dart';

void main() {
  testWidgets('LoginScreen renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    expect(find.text('Connexion'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.byType(ElevatedButton), findsOneWidget);
  });
}
import 'package:flutter/material.dart';
import 'package:scrinite/core/errors/failures.dart';