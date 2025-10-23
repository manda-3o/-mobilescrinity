import 'package:scrinite/core/errors/failures.dart';
import 'package:scrinite/data/datasources/remote/notification_remote_datasource.dart';
import 'package:scrinite/domain/entities/notification.dart'
    as domain_notification;
import 'package:dartz/dartz.dart' as dartz;

class NotificationRepository {
  final NotificationRemoteDataSource remoteDataSource;

  NotificationRepository(this.remoteDataSource);

  Future<dartz.Either<Failure, List<domain_notification.NotificationEntity>>>
      getNotifications() async {
    try {
      final notifications = await remoteDataSource.getNotifications();
      final entities = notifications
          .map((m) => domain_notification.NotificationEntity(
                id: m.id,
                title: m.title,
                body: m.body,
                isRead: m.isRead,
                createdAt: m.createdAt,
              ))
          .toList();
      return dartz.Right(entities);
    } catch (e) {
      return dartz.Left(ServerFailure(e.toString()));
    }
  }

  Future<dartz.Either<Failure, domain_notification.NotificationEntity>>
      markAsRead(String notificationId) async {
    try {
      final notification = await remoteDataSource.markAsRead(notificationId);
      final entity = domain_notification.NotificationEntity(
        id: notification.id,
        title: notification.title,
        body: notification.body,
        isRead: notification.isRead,
        createdAt: notification.createdAt,
      );
      return dartz.Right(entity);
    } catch (e) {
      return dartz.Left(ServerFailure(e.toString()));
    }
  }
}
