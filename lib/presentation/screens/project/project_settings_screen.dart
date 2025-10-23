import 'package:flutter/material.dart';

class ProjectSettingsScreen extends StatelessWidget {
  const ProjectSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres du projet')),
      body: const Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            ListTile(
              title: Text('Nom du projet'),
              trailing: Icon(Icons.edit),
            ),
            ListTile(
              title: Text('Description'),
              trailing: Icon(Icons.edit),
            ),
            ListTile(
              title: Text('Supprimer le projet'),
              textColor: Colors.red,
            ),
          ],
        ),
      ),
    );
  }
}
