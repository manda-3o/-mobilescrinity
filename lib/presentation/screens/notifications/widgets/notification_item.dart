import 'package:flutter/material.dart';

class NotificationItem extends StatelessWidget {
  final String title;
  final String body;
  final bool isRead;

  const NotificationItem({
    super.key,
    required this.title,
    required this.body,
    required this.isRead,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      subtitle: Text(body),
      trailing: isRead
          ? null
          : const Icon(Icons.circle, color: Colors.blue, size: 12),
    );
  }
}
