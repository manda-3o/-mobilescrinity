class FileModel {
  final String id;
  final String name;
  final String url;
  final String taskId;

  FileModel({
    required this.id,
    required this.name,
    required this.url,
    required this.taskId,
  });

  factory FileModel.fromJson(Map<String, dynamic> json) {
    return FileModel(
      id: json['id'],
      name: json['name'],
      url: json['url'],
      taskId: json['taskId'],
    );
  }
}
