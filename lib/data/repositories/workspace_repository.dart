import 'package:scrinite/core/errors/failures.dart';
import 'package:scrinite/data/datasources/remote/workspace_remote_datasource.dart';
import 'package:scrinite/domain/entities/workspace.dart';
import 'package:dartz/dartz.dart' as dartz;

class WorkspaceRepository {
  final WorkspaceRemoteDataSource remoteDataSource;

  WorkspaceRepository(this.remoteDataSource);

  Future<dartz.Either<Failure, List<Workspace>>> getWorkspaces() async {
    try {
      final workspaces = await remoteDataSource.getWorkspaces();
      final entities =
          workspaces.map((m) => Workspace(id: m.id, name: m.name)).toList();
      return dartz.Right(entities);
    } catch (e) {
      return dartz.Left(ServerFailure(e.toString()));
    }
  }

  Future<dartz.Either<Failure, Workspace>> createWorkspace(String name) async {
    try {
      final workspace = await remoteDataSource.createWorkspace(name);
      final entity = Workspace(id: workspace.id, name: workspace.name);
      return dartz.Right(entity);
    } catch (e) {
      return dartz.Left(ServerFailure(e.toString()));
    }
  }
}
