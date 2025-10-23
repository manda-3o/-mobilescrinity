import 'package:flutter/material.dart';
import 'package:scrinite/domain/entities/project.dart';

class ProjectCard extends StatelessWidget {
  final Project project;

  const ProjectCard({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.folder),
        title: Text(project.name),
        subtitle: Text(project.description),
        onTap: () => Navigator.pushNamed(
          context,
          '/project-kanban',
          arguments: project.id,
        ),
      ),
    );
  }
}
