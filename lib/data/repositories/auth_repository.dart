import 'package:scrinite/core/errors/failures.dart';
import 'package:scrinite/data/datasources/remote/auth_remote_datasource.dart';
import 'package:scrinite/domain/entities/user.dart';
import 'package:dartz/dartz.dart';

class AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepository(this.remoteDataSource);

  Future<Either<Failure, User>> login(
    String email,
    String password,
  ) async {
    try {
      final userModel = await remoteDataSource.login(email, password);
      final user = User(
        id: userModel.id,
        name: userModel.name,
        email: userModel.email,
        googleId: userModel.googleId,
        facebookId: userModel.facebookId,
        githubId: userModel.githubId,
      );
      return Right(user);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, User>> signInWithGoogle() async {
    try {
      final userModel = await remoteDataSource.signInWithGoogle();
      final user = User(
        id: userModel.id,
        name: userModel.name,
        email: userModel.email,
        googleId: userModel.googleId,
        facebookId: userModel.facebookId,
        githubId: userModel.githubId,
      );
      return Right(user);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, User>> signInWithFacebook() async {
    try {
      final userModel = await remoteDataSource.signInWithFacebook();
      final user = User(
        id: userModel.id,
        name: userModel.name,
        email: userModel.email,
        googleId: userModel.googleId,
        facebookId: userModel.facebookId,
        githubId: userModel.githubId,
      );
      return Right(user);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, User>> signInWithGitHub() async {
    try {
      final userModel = await remoteDataSource.signInWithGitHub();
      final user = User(
        id: userModel.id,
        name: userModel.name,
        email: userModel.email,
        googleId: userModel.googleId,
        facebookId: userModel.facebookId,
        githubId: userModel.githubId,
      );
      return Right(user);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  // Basic register implementation (stub). Replace with real remote call when available.
  Future<Either<Failure, User>> register(
      String name, String email, String password) async {
    try {
      // create a simple User instance; real implementation should call remoteDataSource.register
      final user = User(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: name,
          email: email);
      return Right(user);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
