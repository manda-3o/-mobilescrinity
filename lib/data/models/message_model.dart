class MessageModel {
  final String id;
  final String content;
  final String senderId;
  final DateTime sentAt;

  MessageModel({
    required this.id,
    required this.content,
    required this.senderId,
    required this.sentAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'],
      content: json['content'],
      senderId: json['senderId'],
      sentAt: DateTime.parse(json['sentAt']),
    );
  }
}
