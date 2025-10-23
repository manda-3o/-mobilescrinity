import 'package:scrinite/core/errors/failures.dart';
import 'package:scrinite/data/repositories/workspace_repository.dart';
import 'package:scrinite/domain/entities/workspace.dart';
import 'package:dartz/dartz.dart' as dartz;

class UpdateWorkspaceUseCase {
  final WorkspaceRepository repository;

  UpdateWorkspaceUseCase(this.repository);

  Future<dartz.Either<Failure, Workspace>> call({
    required String workspaceId,
    required String name,
  }) async {
    // Logique pour mettre à jour un espace de travail (stub)
    return dartz.Right(Workspace(id: '', name: ''));
  }
}
