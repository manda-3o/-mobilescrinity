import 'package:scrinite/core/errors/failures.dart';
import 'package:scrinite/data/datasources/remote/file_remote_datasource.dart';
import 'package:scrinite/domain/entities/file.dart' as domain_file;
import 'package:dartz/dartz.dart' as dartz;

class FileRepository {
  final FileRemoteDataSource remoteDataSource;

  FileRepository(this.remoteDataSource);

  Future<dartz.Either<Failure, List<domain_file.FileEntity>>> getFiles(
      String taskId) async {
    try {
      final files = await remoteDataSource.getFiles(taskId);
      final entities = files
          .map((m) => domain_file.FileEntity(
                id: m.id,
                name: m.name,
                url: m.url,
                taskId: m.taskId,
              ))
          .toList();
      return dartz.Right(entities);
    } catch (e) {
      return dartz.Left(ServerFailure(e.toString()));
    }
  }

  Future<dartz.Either<Failure, domain_file.FileEntity>> uploadFile({
    required String taskId,
    required String filePath,
  }) async {
    try {
      final file = await remoteDataSource.uploadFile(
        taskId: taskId,
        filePath: filePath,
      );
      final entity = domain_file.FileEntity(
        id: file.id,
        name: file.name,
        url: file.url,
        taskId: file.taskId,
      );
      return dartz.Right(entity);
    } catch (e) {
      return dartz.Left(ServerFailure(e.toString()));
    }
  }
}
