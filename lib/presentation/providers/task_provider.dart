// lib/presentation/providers/task_provider.dart
import 'package:flutter/material.dart';
import 'package:scrinite/domain/usecases/task/get_tasks_usecase.dart';
import 'package:scrinite/domain/entities/task.dart';
import 'package:scrinite/domain/entities/column.dart' as domain_column;

class TaskProvider with ChangeNotifier {
  final GetTasksUseCase getTasksUseCase;
  List<Task> _tasks = [];

  List<Task> get tasks => _tasks;

  TaskProvider(this.getTasksUseCase);

  Future<void> fetchTasks(String projectId) async {
    final result = await getTasksUseCase(projectId);
    result.fold(
      (failure) => null,
      (tasks) {
        _tasks = tasks;
        notifyListeners();
      },
    );
  }

  List<Task> getTasksByColumn(String columnId) {
    return _tasks.where((task) => task.projectId == columnId).toList();
  }

  List<domain_column.ColumnEntity> getColumnsByProject(String projectId) {
    // Stub: return a default set of columns; real implementation should come from repository
    return [
      domain_column.ColumnEntity(
          id: 'todo', name: 'À faire', projectId: projectId),
      domain_column.ColumnEntity(
          id: 'in_progress', name: 'En cours', projectId: projectId),
      domain_column.ColumnEntity(
          id: 'done', name: 'Fait', projectId: projectId),
    ];
  }

  Task? getTaskById(String id) {
    try {
      return _tasks.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }
}
