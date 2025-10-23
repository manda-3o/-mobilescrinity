import 'package:flutter/material.dart';
import 'package:scrinite/domain/usecases/notification/get_notifications_usecase.dart';
import 'package:scrinite/domain/entities/notification.dart'
    as domain_notification;

class NotificationProvider with ChangeNotifier {
  final GetNotificationsUseCase getNotificationsUseCase;
  List<domain_notification.NotificationEntity> _notifications = [];

  List<domain_notification.NotificationEntity> get notifications =>
      _notifications;

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  void markAsRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1 && !_notifications[idx].isRead) {
      final n = _notifications[idx];
      _notifications[idx] = domain_notification.NotificationEntity(
        id: n.id,
        title: n.title,
        body: n.body,
        isRead: true,
        createdAt: n.createdAt,
      );
      notifyListeners();
    }
  }

  NotificationProvider(this.getNotificationsUseCase);

  Future<void> fetchNotifications() async {
    final result = await getNotificationsUseCase();
    result.fold((failure) => null, (notifications) {
      _notifications = notifications;
      notifyListeners();
    });
  }
}
