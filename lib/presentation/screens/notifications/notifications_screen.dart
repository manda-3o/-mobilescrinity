import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scrinite/presentation/providers/notification_provider.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final np = Provider.of<NotificationProvider>(context);
    final notes = np.notifications;

    return Scaffold(
      key: const Key('notifications_screen'),
      appBar: AppBar(title: const Text('Notifications')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: notes.isEmpty
            ? const Center(child: Text('Aucune notification'))
            : ListView.builder(
                itemCount: notes.length,
                itemBuilder: (context, index) {
                  final n = notes[index];
                  return Dismissible(
                    key: Key('notification_${n.id}'),
                    onDismissed: (_) {
                      np.markAsRead(n.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Notification marquée comme lue')),
                      );
                    },
                    child: ListTile(
                      title: Text(n.title),
                      subtitle: Text(n.body),
                      leading: Icon(n.isRead
                          ? Icons.mark_email_read
                          : Icons.mark_email_unread),
                      tileColor: n.isRead ? Colors.grey.shade100 : null,
                      onTap: () {
                        np.markAsRead(n.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Ouvert: ${n.title}')),
                        );
                      },
                    ),
                  );
                },
              ),
      ),
    );
  }
}
