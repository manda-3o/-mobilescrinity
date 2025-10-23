import 'package:scrinite/core/errors/failures.dart';
import 'package:scrinite/data/repositories/workspace_repository.dart';
import 'package:scrinite/domain/entities/workspace.dart';
import 'package:dartz/dartz.dart';

class GetWorkspacesUseCase {
  final WorkspaceRepository repository;

  GetWorkspacesUseCase(this.repository);

  Future<Either<Failure, List<Workspace>>> call() async {
    return await repository.getWorkspaces();
  }
}
