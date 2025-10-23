import 'package:scrinite/core/network/dio_client.dart';
import 'package:scrinite/data/models/task_model.dart';

class TaskRemoteDataSource {
  final DioClient dioClient;

  TaskRemoteDataSource(this.dioClient);

  Future<List<TaskModel>> getTasks(String projectId) async {
    final response = await dioClient.dio.get('/projects/$projectId/tasks');
    return (response.data as List)
        .map((json) => TaskModel.fromJson(json))
        .toList();
  }

  Future<TaskModel> createTask({
    required String projectId,
    required String title,
    required String description,
  }) async {
    final response = await dioClient.dio.post(
      '/projects/$projectId/tasks',
      data: {'title': title, 'description': description},
    );
    return TaskModel.fromJson(response.data);
  }
}
