import 'package:scrinite/core/errors/failures.dart';
import 'package:scrinite/data/repositories/task_repository.dart';
import 'package:scrinite/domain/entities/task.dart';
import 'package:dartz/dartz.dart' as dartz;

class GetTasksUseCase {
  final TaskRepository repository;

  GetTasksUseCase(this.repository);

  Future<dartz.Either<Failure, List<Task>>> call(String projectId) async {
    return await repository.getTasks(projectId);
  }
}
