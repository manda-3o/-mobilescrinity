import 'package:flutter/material.dart';
import 'package:scrinite/data/models/project_model.dart';

class ProjectCard extends StatelessWidget {
  final ProjectModel project;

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
