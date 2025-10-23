import 'package:scrinite/core/errors/failures.dart';
import 'package:scrinite/data/repositories/auth_repository.dart';
import 'package:scrinite/domain/entities/user.dart';
import 'package:dartz/dartz.dart';

class LoginWithGitHubUseCase {
  final AuthRepository repository;

  LoginWithGitHubUseCase(this.repository);

  Future<Either<Failure, User>> call() async {
    return await repository.signInWithGitHub();
  }
}
