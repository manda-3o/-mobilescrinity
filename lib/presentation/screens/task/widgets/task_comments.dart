import 'package:flutter/material.dart';

class TaskComments extends StatelessWidget {
  const TaskComments({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Commentaires:', style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          ListTile(
            leading: CircleAvatar(child: Text('A')),
            title: Text('Alice'),
            subtitle: Text('Bon travail !'),
          ),
          ListTile(
            leading: CircleAvatar(child: Text('B')),
            title: Text('Bob'),
            subtitle: Text('Merci !'),
          ),
          TextField(
            decoration: InputDecoration(
              hintText: 'Ajouter un commentaire...',
              suffixIcon: Icon(Icons.send),
            ),
          ),
        ],
      ),
    );
  }
}
