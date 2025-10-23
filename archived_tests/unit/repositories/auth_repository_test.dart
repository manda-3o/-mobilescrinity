import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:scrinite/data/repositories/auth_repository.dart';
import 'package:scrinite/data/datasources/remote/auth_remote_datasource.dart';
import 'package:scrinite/data/models/user_model.dart';
import 'package:dartz/dartz.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

void main() {
  late AuthRepository authRepository;
  late MockAuthRemoteDataSource mockRemoteDataSource;

  setUp(() {
    mockRemoteDataSource = MockAuthRemoteDataSource();
    authRepository = AuthRepository(mockRemoteDataSource);
  });

  group('login', () {
    test('should return UserModel when login is successful', () async {
      when(mockRemoteDataSource.login(any, any))
          .thenAnswer((_) async => UserModel(id: '1', name: 'Test', email: 'test@example.com'));

      final result = await authRepository.login('test@example.com', 'password');

      expect(result, isA<Right>());
    });
  });
}
import 'package:scrinite/core/errors/failures.dart';
import 'package:scrinite/data/repositories/auth_repository.dart';