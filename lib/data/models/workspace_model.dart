class WorkspaceModel {
  final String id;
  final String name;
  final List<dynamic> projects;

  WorkspaceModel({
    required this.id,
    required this.name,
    required this.projects,
  });

  factory WorkspaceModel.fromJson(Map<String, dynamic> json) {
    return WorkspaceModel(
      id: json['id'],
      name: json['name'],
      projects: json['projects'] ?? [],
    );
  }
}
