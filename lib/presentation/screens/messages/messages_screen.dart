import 'package:flutter/material.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: const Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            ListTile(
              leading: CircleAvatar(),
              title: Text('Conversation 1'),
              subtitle: Text('Dernier message...'),
            ),
            ListTile(
              leading: CircleAvatar(),
              title: Text('Conversation 2'),
              subtitle: Text('Dernier message...'),
            ),
          ],
        ),
      ),
    );
  }
}
