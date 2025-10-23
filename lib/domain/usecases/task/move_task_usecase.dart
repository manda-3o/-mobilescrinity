import 'package:scrinite/core/errors/failures.dart';
import 'package:scrinite/data/repositories/task_repository.dart';
import 'package:scrinite/domain/entities/task.dart';
import 'package:dartz/dartz.dart' as dartz;

class MoveTaskUseCase {
  final TaskRepository repository;

  MoveTaskUseCase(this.repository);

  Future<dartz.Either<Failure, Task>> call({
    required String taskId,
    required String newColumnId,
  }) async {
    // Logique pour déplacer une tâche (stub)
    return dartz.Right(Task(id: '', title: '', description: '', projectId: ''));
  }
}
