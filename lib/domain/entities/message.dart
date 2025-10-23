class Message {
  final String id;
  final String content;
  final String senderId;
  final DateTime sentAt;

  Message({
    required this.id,
    required this.content,
    required this.senderId,
    required this.sentAt,
  });
}
