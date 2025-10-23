import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:scrinite/domain/usecases/auth/login_usecase.dart';
import 'package:scrinite/data/repositories/auth_repository.dart';
import 'package:scrinite/domain/entities/user.dart';
import 'package:dartz/dartz.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late LoginUseCase loginUseCase;
  late MockAuthRepository mockAuthRepository;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    loginUseCase = LoginUseCase(mockAuthRepository);
  });

  test('should return User when login is successful', () async {
    when(mockAuthRepository.login(any, any))
        .thenAnswer((_) async => const Right(User(id: '1', name: 'Test', email: 'test@example.com')));

    final result = await loginUseCase('test@example.com', 'password');

    expect(result, isA<Right>());
  });
}
import 'package:scrinite/core/errors/failures.dart';
import 'package:scrinite/data/repositories/auth_repository.dart';