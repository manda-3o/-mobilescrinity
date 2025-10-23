import 'package:scrinite/core/errors/failures.dart';
import 'package:scrinite/data/repositories/auth_repository.dart';
import 'package:scrinite/domain/entities/user.dart';
import 'package:dartz/dartz.dart';

class LoginUseCase {
  final AuthRepository repository;

  LoginUseCase(this.repository);

  Future<Either<Failure, User>> call(String email, String password) async {
    return await repository.login(email, password);
  }
}
