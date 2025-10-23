import 'package:flutter/material.dart';
import 'package:scrinite/domain/entities/column.dart';
import 'package:scrinite/domain/entities/task.dart';
import 'package:scrinite/presentation/widgets/kanban/draggable_task.dart';

class DroppableColumn extends StatefulWidget {
  final ColumnEntity column;
  final List<Task> tasks;

  const DroppableColumn({super.key, required this.column, required this.tasks});

  @override
  State<DroppableColumn> createState() => _DroppableColumnState();
}

class _DroppableColumnState extends State<DroppableColumn> {
  @override
  Widget build(BuildContext context) {
    return DragTarget<Task>(
      builder: (context, candidateData, rejectedData) {
        return Container(
          width: 300,
          margin: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  widget.column.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              ...widget.tasks.map((task) => DraggableTask(task: task)).toList(),
            ],
          ),
        );
      },
      onAcceptWithDetails: (details) {
        final task = details.data;
        setState(() {
          widget.tasks.add(task);
        });
      },
    );
  }
}
