import 'package:flutter/material.dart';
import 'package:scrinite/domain/entities/task.dart';

class DraggableTask extends StatelessWidget {
  final Task task;

  const DraggableTask({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return Draggable(
      data: task,
      feedback: Material(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(task.title),
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.5, child: TaskCard(task: task)),
      child: TaskCard(task: task),
    );
  }
}

class TaskCard extends StatelessWidget {
  final Task task;

  const TaskCard({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ListTile(
          title: Text(task.title),
          subtitle: Text(task.description),
        ),
      ),
    );
  }
}
