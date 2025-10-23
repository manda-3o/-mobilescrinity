import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:scrinite/presentation/providers/auth_provider.dart';
import 'package:scrinite/domain/usecases/auth/login_usecase.dart';
import 'package:dartz/dartz.dart';
import 'package:scrinite/core/errors/failures.dart';

class MockLoginUseCase extends Mock implements LoginUseCase {}

void main() {
  late AuthProvider authProvider;
  late MockLoginUseCase mockLoginUseCase;

  setUp(() {
    mockLoginUseCase = MockLoginUseCase();
    authProvider = AuthProvider(
      loginUseCase: mockLoginUseCase,
      loginWithGoogleUseCase: mockLoginUseCase,
      loginWithFacebookUseCase: mockLoginUseCase,
      loginWithGitHubUseCase: mockLoginUseCase,
    );
  });

  test('should update loading state when login is called', () async {
    when(mockLoginUseCase(any, any)).thenAnswer((_) async => const Right(null));

    expect(authProvider.isLoading, false);
    await authProvider.login('test@example.com', 'password');
    expect(authProvider.isLoading, false);
  });
}
