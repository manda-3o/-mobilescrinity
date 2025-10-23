import 'package:scrinite/core/network/dio_client.dart';
import 'package:scrinite/data/models/notification_model.dart';

class NotificationRemoteDataSource {
  final DioClient dioClient;

  NotificationRemoteDataSource(this.dioClient);

  Future<List<NotificationModel>> getNotifications() async {
    final response = await dioClient.dio.get('/notifications');
    return (response.data as List)
        .map((json) => NotificationModel.fromJson(json))
        .toList();
  }

  Future<NotificationModel> markAsRead(String notificationId) async {
    final response = await dioClient.dio.put(
      '/notifications/$notificationId/mark-as-read',
    );
    return NotificationModel.fromJson(response.data);
  }
}
