import 'package:flutter/material.dart';
import 'package:scrinite/presentation/widgets/kanban/droppable_column.dart';
import 'package:scrinite/presentation/providers/task_provider.dart';
import 'package:provider/provider.dart';

class ProjectKanbanScreen extends StatelessWidget {
  final String projectId;

  const ProjectKanbanScreen({super.key, required this.projectId});

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context);
    final columns = taskProvider.getColumnsByProject(projectId);

    return Scaffold(
      appBar: AppBar(title: const Text('Tableau Kanban')),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: columns.map((column) {
            return DroppableColumn(
              column: column,
              tasks: taskProvider.getTasksByColumn(column.id),
            );
          }).toList(),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            Navigator.pushNamed(context, '/create-task', arguments: projectId),
        child: const Icon(Icons.add),
      ),
    );
  }
}
