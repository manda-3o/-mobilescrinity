import 'package:scrinite/core/errors/failures.dart';
import 'package:scrinite/data/repositories/project_repository.dart';
import 'package:scrinite/domain/entities/project.dart';
import 'package:dartz/dartz.dart' as dartz;

class GetProjectsUseCase {
  final ProjectRepository repository;

  GetProjectsUseCase(this.repository);

  Future<dartz.Either<Failure, List<Project>>> call(String workspaceId) async {
    return await repository.getProjects(workspaceId);
  }
}
