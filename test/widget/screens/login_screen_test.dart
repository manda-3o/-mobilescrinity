import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:scrinite/presentation/screens/auth/login_screen.dart';
import 'package:scrinite/presentation/providers/auth_provider.dart';
import 'package:scrinite/domain/usecases/auth/login_usecase.dart';
import 'package:scrinite/domain/usecases/auth/login_with_google_usecase.dart';
import 'package:scrinite/domain/usecases/auth/login_with_facebook_usecase.dart';
import 'package:scrinite/domain/usecases/auth/login_with_github_usecase.dart';
import 'package:dartz/dartz.dart';
import 'package:scrinite/domain/entities/user.dart';
import 'package:scrinite/core/errors/failures.dart';

// Minimal fake usecases for widget tests
class WidgetFakeLoginUseCase implements LoginUseCase {
  @override
  late final repository;
  @override
  Future<Either<Failure, User>> call(String email, String password) async =>
      Right(User(id: '1', name: 'Test', email: 'test@example.com'));
}

class WidgetFakeGoogle implements LoginWithGoogleUseCase {
  @override
  late final repository;
  @override
  Future<Either<Failure, User>> call() async =>
      Right(User(id: '1', name: 'G', email: 'g@example.com'));
}

class WidgetFakeFacebook implements LoginWithFacebookUseCase {
  @override
  late final repository;
  @override
  Future<Either<Failure, User>> call() async =>
      Right(User(id: '1', name: 'F', email: 'f@example.com'));
}

class WidgetFakeGithub implements LoginWithGitHubUseCase {
  @override
  late final repository;
  @override
  Future<Either<Failure, User>> call() async =>
      Right(User(id: '1', name: 'H', email: 'h@example.com'));
}

void main() {
  testWidgets('LoginScreen renders correctly', (WidgetTester tester) async {
    final provider = AuthProvider(
      loginUseCase: WidgetFakeLoginUseCase(),
      loginWithGoogleUseCase: WidgetFakeGoogle(),
      loginWithFacebookUseCase: WidgetFakeFacebook(),
      loginWithGitHubUseCase: WidgetFakeGithub(),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider<AuthProvider>.value(
          value: provider,
          child: const LoginScreen(),
        ),
      ),
    );

    expect(find.text('Connexion'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.byType(ElevatedButton), findsOneWidget);
  });
}
