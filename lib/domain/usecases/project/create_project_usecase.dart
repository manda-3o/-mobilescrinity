import 'package:scrinite/core/errors/failures.dart';
import 'package:scrinite/data/repositories/project_repository.dart';
import 'package:scrinite/domain/entities/project.dart';
import 'package:dartz/dartz.dart';

class CreateProjectUseCase {
  final ProjectRepository repository;

  CreateProjectUseCase(this.repository);

  Future<Either<Failure, Project>> call({
    required String workspaceId,
    required String name,
    required String description,
  }) async {
    return await repository.createProject(
      workspaceId: workspaceId,
      name: name,
      description: description,
    );
  }
}
