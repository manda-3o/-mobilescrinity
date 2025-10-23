class ColumnModel {
  final String id;
  final String name;
  final String projectId;

  ColumnModel({required this.id, required this.name, required this.projectId});

  factory ColumnModel.fromJson(Map<String, dynamic> json) {
    return ColumnModel(
      id: json['id'],
      name: json['name'],
      projectId: json['projectId'],
    );
  }
}
