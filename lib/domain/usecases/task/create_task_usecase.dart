import 'package:scrinite/core/errors/failures.dart';
import 'package:scrinite/data/repositories/task_repository.dart';
import 'package:scrinite/domain/entities/task.dart';
import 'package:dartz/dartz.dart' as dartz;

class CreateTaskUseCase {
  final TaskRepository repository;

  CreateTaskUseCase(this.repository);

  Future<dartz.Either<Failure, Task>> call({
    required String projectId,
    required String title,
    required String description,
  }) async {
    return await repository.createTask(
      projectId: projectId,
      title: title,
      description: description,
    );
  }
}
