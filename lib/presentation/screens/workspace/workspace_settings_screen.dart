import 'package:flutter/material.dart';

class WorkspaceSettingsScreen extends StatelessWidget {
  const WorkspaceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres de l\'espace')),
      body: const Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            ListTile(
              title: Text('Nom de l\'espace'),
              trailing: Icon(Icons.edit),
            ),
            ListTile(
              title: Text('Membres'),
              trailing: Icon(Icons.arrow_forward),
            ),
            ListTile(title: Text('Supprimer l\'espace'), textColor: Colors.red),
          ],
        ),
      ),
    );
  }
}
