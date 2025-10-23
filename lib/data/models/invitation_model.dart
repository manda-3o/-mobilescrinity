class InvitationModel {
  final String id;
  final String workspaceId;
  final String email;
  final String status;

  InvitationModel({
    required this.id,
    required this.workspaceId,
    required this.email,
    required this.status,
  });

  factory InvitationModel.fromJson(Map<String, dynamic> json) {
    return InvitationModel(
      id: json['id'],
      workspaceId: json['workspaceId'],
      email: json['email'],
      status: json['status'],
    );
  }
}
