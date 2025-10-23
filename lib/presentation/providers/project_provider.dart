import 'package:flutter/material.dart';
import 'package:scrinite/domain/entities/project.dart';

class ProjectProvider with ChangeNotifier {
  final List<Project> _projects = [];

  List<Project> get projects => _projects;

  List<Project> getProjectsByWorkspace(String workspaceId) {
    return _projects
        .where((project) => project.workspaceId == workspaceId)
        .toList();
  }

  Future<void> createProject({
    required String workspaceId,
    required String name,
    required String description,
  }) async {
    // Logique pour créer un projet (appel usecase)
    notifyListeners();
  }
}
