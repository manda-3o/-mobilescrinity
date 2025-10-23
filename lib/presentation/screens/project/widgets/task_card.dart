import 'package:flutter/material.dart';
import 'package:scrinite/data/models/task_model.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;

  const TaskCard({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        title: Text(task.title),
        subtitle: Text(task.description),
        trailing: const Icon(Icons.drag_handle),
        onTap: () {
          Navigator.pushNamed(
            context,
            '/task-detail',
            arguments: task.id,
          );
        },
      ),
    );
  }
}
