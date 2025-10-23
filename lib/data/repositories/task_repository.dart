import 'package:scrinite/core/errors/failures.dart';
import 'package:scrinite/data/datasources/remote/task_remote_datasource.dart';
import 'package:scrinite/domain/entities/task.dart';
import 'package:dartz/dartz.dart' as dartz;

class TaskRepository {
  final TaskRemoteDataSource remoteDataSource;

  TaskRepository(this.remoteDataSource);

  Future<dartz.Either<Failure, List<Task>>> getTasks(String projectId) async {
    try {
      final tasksModel = await remoteDataSource.getTasks(projectId);
      final tasks = tasksModel
          .map((m) => Task(
                id: m.id,
                title: m.title,
                description: m.description,
                projectId: m.projectId,
              ))
          .toList();
      return dartz.Right(tasks);
    } catch (e) {
      return dartz.Left(ServerFailure(e.toString()));
    }
  }

  Future<dartz.Either<Failure, Task>> createTask({
    required String projectId,
    required String title,
    required String description,
  }) async {
    try {
      final taskModel = await remoteDataSource.createTask(
        projectId: projectId,
        title: title,
        description: description,
      );
      final task = Task(
        id: taskModel.id,
        title: taskModel.title,
        description: taskModel.description,
        projectId: taskModel.projectId,
      );
      return dartz.Right(task);
    } catch (e) {
      return dartz.Left(ServerFailure(e.toString()));
    }
  }
}
