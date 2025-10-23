class TaskModel {
  final String id;
  final String title;
  final String description;
  final String projectId;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.projectId,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      projectId: json['projectId'],
    );
  }
}
