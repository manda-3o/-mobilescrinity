class TagModel {
  final String id;
  final String name;
  final String color;

  TagModel({required this.id, required this.name, required this.color});

  factory TagModel.fromJson(Map<String, dynamic> json) {
    return TagModel(id: json['id'], name: json['name'], color: json['color']);
  }
}
