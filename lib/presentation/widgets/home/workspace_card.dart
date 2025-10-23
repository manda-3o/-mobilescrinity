import 'package:flutter/material.dart';
import 'package:scrinite/domain/entities/workspace.dart';

class WorkspaceCard extends StatelessWidget {
  final Workspace workspace;
  const WorkspaceCard({super.key, required this.workspace});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(workspace.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('ID: ${workspace.id}'),
          ],
        ),
      ),
    );
  }
}
