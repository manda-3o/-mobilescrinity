import 'package:scrinite/core/errors/failures.dart';
import 'package:scrinite/data/repositories/task_repository.dart';
import 'package:scrinite/domain/entities/task.dart';
import 'package:dartz/dartz.dart' as dartz;

class UpdateTaskUseCase {
  final TaskRepository repository;

  UpdateTaskUseCase(this.repository);

  Future<dartz.Either<Failure, Task>> call({
    required String taskId,
    required String title,
    required String description,
  }) async {
    // Logique pour mettre à jour une tâche (stub)
    return dartz.Right(Task(id: '', title: '', description: '', projectId: ''));
  }
}
