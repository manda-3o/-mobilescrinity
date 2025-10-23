class User {
  final String id;
  final String name;
  final String email;
  final String? googleId;
  final String? facebookId;
  final String? githubId;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.googleId,
    this.facebookId,
    this.githubId,
  });
}
