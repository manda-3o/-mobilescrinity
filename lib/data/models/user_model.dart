class UserModel {
  final String id;
  final String name;
  final String email;
  final String? googleId;
  final String? facebookId;
  final String? githubId;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.googleId,
    this.facebookId,
    this.githubId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      googleId: json['googleId'],
      facebookId: json['facebookId'],
      githubId: json['githubId'],
    );
  }
}
