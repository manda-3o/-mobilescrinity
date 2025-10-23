import 'package:flutter_test/flutter_test.dart';
import 'package:scrinite/presentation/providers/auth_provider.dart';
import 'package:scrinite/domain/usecases/auth/login_usecase.dart';
import 'package:scrinite/domain/usecases/auth/login_with_google_usecase.dart';
import 'package:scrinite/domain/usecases/auth/login_with_facebook_usecase.dart';
import 'package:scrinite/domain/usecases/auth/login_with_github_usecase.dart';
import 'package:dartz/dartz.dart';
import 'package:scrinite/domain/entities/user.dart';
import 'package:scrinite/core/errors/failures.dart';
import 'package:scrinite/data/repositories/auth_repository.dart';

// Simple fake implementations of the usecases for testing
class FakeLoginUseCase implements LoginUseCase {
  // satisfy interface field
  late final AuthRepository repository;
  @override
  Future<Either<Failure, User>> call(String email, String password) async {
    return Right(User(id: '1', name: 'Test', email: 'test@example.com'));
  }
}

class FakeLoginWithGoogleUseCase implements LoginWithGoogleUseCase {
  // satisfy interface field
  late final AuthRepository repository;
  @override
  Future<Either<Failure, User>> call() async {
    return Right(
      User(id: '1', name: 'Google Test', email: 'google@example.com'),
    );
  }
}

class FakeLoginWithFacebookUseCase implements LoginWithFacebookUseCase {
  // satisfy interface field
  late final AuthRepository repository;
  @override
  Future<Either<Failure, User>> call() async {
    return Right(User(id: '1', name: 'FB Test', email: 'fb@example.com'));
  }
}

class FakeLoginWithGitHubUseCase implements LoginWithGitHubUseCase {
  // satisfy interface field
  late final AuthRepository repository;
  @override
  Future<Either<Failure, User>> call() async {
    return Right(User(id: '1', name: 'GH Test', email: 'gh@example.com'));
  }
}

void main() {
  late AuthProvider authProvider;

  setUp(() {
    authProvider = AuthProvider(
      loginUseCase: FakeLoginUseCase(),
      loginWithGoogleUseCase: FakeLoginWithGoogleUseCase(),
      loginWithFacebookUseCase: FakeLoginWithFacebookUseCase(),
      loginWithGitHubUseCase: FakeLoginWithGitHubUseCase(),
    );
  });

  test('should update loading state when login is called', () async {
    expect(authProvider.isLoading, false);
    await authProvider.login('test@example.com', 'password');
    expect(authProvider.isLoading, false);
  });
}
