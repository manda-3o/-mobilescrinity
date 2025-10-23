import 'package:flutter/material.dart';

class TaskChecklist extends StatefulWidget {
  const TaskChecklist({super.key});

  @override
  State<TaskChecklist> createState() => _TaskChecklistState();
}

class _TaskChecklistState extends State<TaskChecklist> {
  List<bool> checklist = [false, false, false];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < checklist.length; i++)
          CheckboxListTile(
            title: Text('Élément ${i + 1}'),
            value: checklist[i],
            onChanged: (value) {
              setState(() {
                checklist[i] = value!;
              });
            },
          ),
        TextButton(
          onPressed: () {
            setState(() {
              checklist.add(false);
            });
          },
          child: const Text('Ajouter un élément'),
        ),
      ],
    );
  }
}
