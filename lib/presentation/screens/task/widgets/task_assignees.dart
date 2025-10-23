import 'package:flutter/material.dart';

class TaskAssignees extends StatelessWidget {
  const TaskAssignees({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Assigné à:', style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              Chip(
                avatar: CircleAvatar(child: Text('A')),
                label: Text('Alice'),
              ),
              Chip(
                avatar: CircleAvatar(child: Text('B')),
                label: Text('Bob'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
