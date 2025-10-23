import 'package:scrinite/core/network/dio_client.dart';
import 'package:scrinite/data/models/file_model.dart';
import 'package:dio/dio.dart';

class FileRemoteDataSource {
  final DioClient dioClient;

  FileRemoteDataSource(this.dioClient);

  Future<List<FileModel>> getFiles(String taskId) async {
    final response = await dioClient.dio.get('/tasks/$taskId/files');
    return (response.data as List)
        .map((json) => FileModel.fromJson(json))
        .toList();
  }

  Future<FileModel> uploadFile({
    required String taskId,
    required String filePath,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath),
    });
    final response = await dioClient.dio.post(
      '/tasks/$taskId/files',
      data: formData,
    );
    return FileModel.fromJson(response.data);
  }
}
