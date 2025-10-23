import 'package:flutter/material.dart';
import 'package:scrinite/domain/entities/column.dart';
import 'package:scrinite/domain/entities/task.dart';
import 'package:scrinite/presentation/widgets/kanban/draggable_task.dart';

class KanbanColumn extends StatelessWidget {
  final ColumnEntity column;
  final List<Task> tasks;

  const KanbanColumn({super.key, required this.column, required this.tasks});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              column.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          ...tasks.map((task) => DraggableTask(task: task)).toList(),
        ],
      ),
    );
  }
}
