class ProjectModel {
  final String id;
  final String name;
  final String description;
  final String workspaceId;

  ProjectModel({
    required this.id,
    required this.name,
    required this.description,
    required this.workspaceId,
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    return ProjectModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      workspaceId: json['workspaceId'],
    );
  }
}
