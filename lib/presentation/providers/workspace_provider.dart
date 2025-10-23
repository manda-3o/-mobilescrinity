import 'package:flutter/material.dart';
import 'package:scrinite/domain/usecases/workspace/get_workspaces_usecase.dart';
import 'package:scrinite/domain/entities/workspace.dart';

class WorkspaceProvider with ChangeNotifier {
  final GetWorkspacesUseCase getWorkspacesUseCase;
  List<Workspace> _workspaces = [];

  List<Workspace> get workspaces => _workspaces;

  WorkspaceProvider(this.getWorkspacesUseCase);

  Future<void> fetchWorkspaces() async {
    final result = await getWorkspacesUseCase();
    result.fold((failure) => null, (workspaces) {
      _workspaces = workspaces;
      notifyListeners();
    });
  }

  // Mock create method to persist a workspace locally for UI/testing
  Future<void> createWorkspace(String name) async {
    final newId = DateTime.now().millisecondsSinceEpoch.toString();
    final ws = Workspace(id: newId, name: name);
    _workspaces = [..._workspaces, ws];
    notifyListeners();
  }
}
