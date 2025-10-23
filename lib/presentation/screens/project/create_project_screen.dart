import 'package:flutter/material.dart';
import 'package:scrinite/presentation/providers/project_provider.dart';
import 'package:provider/provider.dart';

class CreateProjectScreen extends StatefulWidget {
  final String workspaceId;

  const CreateProjectScreen({super.key, required this.workspaceId});

  @override
  State<CreateProjectScreen> createState() => _CreateProjectScreenState();
}

class _CreateProjectScreenState extends State<CreateProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _descriptionController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Read provider without listening (we don't need rebuild here)
    final projectProvider =
        Provider.of<ProjectProvider>(context, listen: false);
    // Capture navigator before the async gap to avoid using context after await
    final navigator = Navigator.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Créer un projet')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nom du projet'),
                validator: (value) => value!.isEmpty ? 'Champ requis' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    await projectProvider.createProject(
                      workspaceId: widget.workspaceId,
                      name: _nameController.text,
                      description: _descriptionController.text,
                    );
                    if (!mounted) return;
                    navigator.pop();
                  }
                },
                child: const Text('Créer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
