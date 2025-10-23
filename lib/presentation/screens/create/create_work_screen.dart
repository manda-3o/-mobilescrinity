import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scrinite/presentation/providers/workspace_provider.dart';

class CreateWorkScreen extends StatefulWidget {
  const CreateWorkScreen({super.key});

  @override
  State<CreateWorkScreen> createState() => _CreateWorkScreenState();
}

class _CreateWorkScreenState extends State<CreateWorkScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('create_work_screen'),
      appBar: AppBar(title: const Text('Create Work')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                key: const Key('create_work_name'),
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Workspace name'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                key: const Key('create_work_submit'),
                onPressed: () async {
                  if (_formKey.currentState?.validate() ?? false) {
                    final provider = context.read<WorkspaceProvider>();
                    final messenger = ScaffoldMessenger.of(context);
                    final navigator = Navigator.of(context);
                    await provider.createWorkspace(_nameCtrl.text);
                    messenger.showSnackBar(
                        const SnackBar(content: Text('Workspace created')));
                    navigator.pop();
                  }
                },
                child: const Text('Create'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
