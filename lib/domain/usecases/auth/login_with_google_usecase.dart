import 'package:scrinite/core/errors/failures.dart';
import 'package:scrinite/data/repositories/auth_repository.dart';
import 'package:scrinite/domain/entities/user.dart';
import 'package:dartz/dartz.dart';

class LoginWithGoogleUseCase {
  final AuthRepository repository;

  LoginWithGoogleUseCase(this.repository);

  Future<Either<Failure, User>> call() async {
    return await repository.signInWithGoogle();
  }
}
