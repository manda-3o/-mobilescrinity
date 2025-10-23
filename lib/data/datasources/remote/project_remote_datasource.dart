import 'package:scrinite/core/network/dio_client.dart';
import 'package:scrinite/data/models/project_model.dart';

class ProjectRemoteDataSource {
  final DioClient dioClient;

  ProjectRemoteDataSource(this.dioClient);

  Future<List<ProjectModel>> getProjects(String workspaceId) async {
    final response = await dioClient.dio.get(
      '/workspaces/$workspaceId/projects',
    );
    return (response.data as List)
        .map((json) => ProjectModel.fromJson(json))
        .toList();
  }

  Future<ProjectModel> createProject({
    required String workspaceId,
    required String name,
    required String description,
  }) async {
    final response = await dioClient.dio.post(
      '/workspaces/$workspaceId/projects',
      data: {'name': name, 'description': description},
    );
    return ProjectModel.fromJson(response.data);
  }
}
