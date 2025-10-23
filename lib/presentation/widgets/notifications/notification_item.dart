import 'package:flutter/material.dart';

class NotificationItem extends StatelessWidget {
  final String title;
  final String body;
  final bool isRead;
  const NotificationItem(
      {super.key,
      required this.title,
      required this.body,
      required this.isRead});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(isRead ? Icons.mark_email_read : Icons.mark_email_unread),
      title: Text(title),
      subtitle: Text(body),
      tileColor: isRead ? Colors.grey.shade100 : null,
    );
  }
}
