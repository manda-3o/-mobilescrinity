import 'package:scrinite/core/errors/failures.dart';
import 'package:scrinite/data/datasources/remote/project_remote_datasource.dart';
import 'package:scrinite/domain/entities/project.dart';
import 'package:dartz/dartz.dart' as dartz;

class ProjectRepository {
  final ProjectRemoteDataSource remoteDataSource;

  ProjectRepository(this.remoteDataSource);

  Future<dartz.Either<Failure, List<Project>>> getProjects(
      String workspaceId) async {
    try {
      final projectsModel = await remoteDataSource.getProjects(workspaceId);
      final projects = projectsModel
          .map((m) => Project(
                id: m.id,
                name: m.name,
                description: m.description,
                workspaceId: m.workspaceId,
              ))
          .toList();
      return dartz.Right(projects);
    } catch (e) {
      return dartz.Left(ServerFailure(e.toString()));
    }
  }

  Future<dartz.Either<Failure, Project>> createProject({
    required String workspaceId,
    required String name,
    required String description,
  }) async {
    try {
      final projectModel = await remoteDataSource.createProject(
        workspaceId: workspaceId,
        name: name,
        description: description,
      );
      final project = Project(
        id: projectModel.id,
        name: projectModel.name,
        description: projectModel.description,
        workspaceId: projectModel.workspaceId,
      );
      return dartz.Right(project);
    } catch (e) {
      return dartz.Left(ServerFailure(e.toString()));
    }
  }
}
