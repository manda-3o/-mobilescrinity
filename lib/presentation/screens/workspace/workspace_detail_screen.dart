import 'package:flutter/material.dart';
import 'package:scrinite/presentation/widgets/workspace/project_card.dart';
import 'package:scrinite/presentation/providers/project_provider.dart';
import 'package:provider/provider.dart';

class WorkspaceDetailScreen extends StatelessWidget {
  final String workspaceId;

  const WorkspaceDetailScreen({super.key, required this.workspaceId});

  @override
  Widget build(BuildContext context) {
    final projectProvider = Provider.of<ProjectProvider>(context);
    final projects = projectProvider.getProjectsByWorkspace(workspaceId);

    return Scaffold(
      appBar: AppBar(title: const Text('Détails de l\'espace')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Projets',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: projects.length,
                itemBuilder: (context, index) {
                  return ProjectCard(project: projects[index]);
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(
          context,
          '/create-project',
          arguments: workspaceId,
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
