import 'package:dio/dio.dart';
import 'package:scrinite/core/config/app_config.dart' as appConf;
import 'package:scrinite/core/errors/exceptions.dart';
import 'package:scrinite/core/network/dio_client.dart';

class ApiClient {
  final DioClient dioClient;

  ApiClient(this.dioClient);

  Future<dynamic> get(String path) async {
    if (appConf.ApiConfig.useMock) {
      return _mockGet(path);
    }
    try {
      final response = await dioClient.dio.get(path);
      return response.data;
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Une erreur est survenue');
    }
  }

  Future<dynamic> post(String path, dynamic data) async {
    if (appConf.ApiConfig.useMock) {
      return _mockPost(path, data);
    }
    try {
      final response = await dioClient.dio.post(path, data: data);
      return response.data;
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Une erreur est survenue');
    }
  }

  // Simple mock implementations for local testing without backend.
  dynamic _mockGet(String path) {
    if (path.contains('/projects')) {
      return [
        {
          'id': 'proj_1',
          'name': 'Demo Project',
          'description': 'Project for local testing',
        }
      ];
    }
    if (path.contains('/tasks')) {
      return [
        {'id': 'task_1', 'title': 'Demo Task', 'completed': false}
      ];
    }
    return {};
  }

  dynamic _mockPost(String path, dynamic data) {
    if (path.contains('/auth')) {
      return {
        'token': 'mock-token',
        'user': {'id': 'user_1', 'name': 'Local User'}
      };
    }
    return {'status': 'ok'};
  }
}
