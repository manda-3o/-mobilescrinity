import 'package:flutter/material.dart';

class TaskTags extends StatelessWidget {
  const TaskTags({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tags:', style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              Chip(
                label: Text('Urgent'),
                backgroundColor: Colors.red,
                labelStyle: TextStyle(color: Colors.white),
              ),
              Chip(
                label: Text('Important'),
                backgroundColor: Colors.orange,
                labelStyle: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
