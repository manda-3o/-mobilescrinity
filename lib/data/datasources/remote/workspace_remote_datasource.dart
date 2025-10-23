import 'package:scrinite/core/network/dio_client.dart';
import 'package:scrinite/data/models/workspace_model.dart';

class WorkspaceRemoteDataSource {
  final DioClient dioClient;

  WorkspaceRemoteDataSource(this.dioClient);

  Future<List<WorkspaceModel>> getWorkspaces() async {
    final response = await dioClient.dio.get('/workspaces');
    return (response.data as List)
        .map((json) => WorkspaceModel.fromJson(json))
        .toList();
  }

  Future<WorkspaceModel> createWorkspace(String name) async {
    final response = await dioClient.dio.post(
      '/workspaces',
      data: {'name': name},
    );
    return WorkspaceModel.fromJson(response.data);
  }
}
