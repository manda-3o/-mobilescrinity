import 'package:scrinite/core/errors/failures.dart';
import 'package:scrinite/data/repositories/file_repository.dart';
import 'package:scrinite/domain/entities/file.dart';
import 'package:dartz/dartz.dart' as dartz;

class GetFilesUseCase {
  final FileRepository repository;

  GetFilesUseCase(this.repository);

  Future<dartz.Either<Failure, List<FileEntity>>> call(String taskId) async {
    return await repository.getFiles(taskId);
  }
}
