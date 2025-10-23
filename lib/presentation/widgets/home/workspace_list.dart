import 'package:flutter/material.dart';
import 'package:scrinite/presentation/widgets/home/workspace_card.dart';
import 'package:scrinite/presentation/providers/workspace_provider.dart';
import 'package:provider/provider.dart';

class WorkspaceList extends StatelessWidget {
  const WorkspaceList({super.key});

  @override
  Widget build(BuildContext context) {
    final workspaceProvider = Provider.of<WorkspaceProvider>(context);
    final workspaces = workspaceProvider.workspaces;

    if (workspaces.isEmpty) {
      return const Center(child: Text('Aucun espace de travail'));
    }

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.8,
      ),
      itemCount: workspaces.length,
      itemBuilder: (context, index) {
        final w = workspaces[index];
        return KeyedSubtree(
          key: Key('workspace_${w.id}'),
          child: WorkspaceCard(workspace: w),
        );
      },
    );
  }
}
