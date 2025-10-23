import 'package:scrinite/core/errors/failures.dart';
import 'package:scrinite/data/repositories/notification_repository.dart';
import 'package:scrinite/domain/entities/notification.dart';
import 'package:dartz/dartz.dart' as dartz;

class GetNotificationsUseCase {
  final NotificationRepository repository;

  GetNotificationsUseCase(this.repository);

  Future<dartz.Either<Failure, List<NotificationEntity>>> call() async {
    return await repository.getNotifications();
  }
}
