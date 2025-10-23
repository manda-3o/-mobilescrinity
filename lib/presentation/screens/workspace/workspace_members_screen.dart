import 'package:flutter/material.dart';

class WorkspaceMembersScreen extends StatelessWidget {
  const WorkspaceMembersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Membres')),
      body: const Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            ListTile(
              leading: CircleAvatar(),
              title: Text('Membre 1'),
              subtitle: Text('membre1@example.com'),
            ),
            ListTile(
              leading: CircleAvatar(),
              title: Text('Membre 2'),
              subtitle: Text('membre2@example.com'),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.add),
      ),
    );
  }
}
