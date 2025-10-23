import 'package:flutter_test/flutter_test.dart';
import 'package:scrinite/domain/usecases/auth/login_usecase.dart';
import 'package:scrinite/data/repositories/auth_repository.dart';
import 'package:scrinite/data/datasources/remote/auth_remote_datasource.dart';
import 'package:scrinite/data/models/user_model.dart';
import 'package:scrinite/domain/entities/user.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:scrinite/core/network/dio_client.dart';

class FakeAuthRemoteDataSource implements AuthRemoteDataSource {
  // provide a minimal DioClient to satisfy the interface
  @override
  final DioClient dioClient = DioClient(Dio());

  @override
  Future<UserModel> login(String email, String password) async {
    return UserModel(id: '1', name: 'Test', email: 'test@example.com');
  }

  @override
  Future<UserModel> signInWithFacebook() async {
    return UserModel(id: '1', name: 'FB Test', email: 'fb@example.com');
  }

  @override
  Future<UserModel> signInWithGoogle() async {
    return UserModel(id: '1', name: 'Google Test', email: 'google@example.com');
  }

  @override
  Future<UserModel> signInWithGitHub() async {
    return UserModel(id: '1', name: 'GH Test', email: 'gh@example.com');
  }
}

void main() {
  late LoginUseCase loginUseCase;
  late AuthRepository authRepository;
  late FakeAuthRemoteDataSource fakeRemoteDataSource;

  setUp(() {
    fakeRemoteDataSource = FakeAuthRemoteDataSource();
    authRepository = AuthRepository(fakeRemoteDataSource);
    loginUseCase = LoginUseCase(authRepository);
  });

  test('should return User when login is successful', () async {
    final result = await loginUseCase('test@example.com', 'password');
    expect(result, isA<Right>());
  });
}
