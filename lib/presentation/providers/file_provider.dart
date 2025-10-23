import 'package:flutter/material.dart';
import 'package:scrinite/domain/usecases/file/get_files_usecase.dart';
import 'package:scrinite/domain/entities/file.dart' as domain_file;

class FileProvider with ChangeNotifier {
  final GetFilesUseCase getFilesUseCase;
  List<domain_file.FileEntity> _files = [];

  List<domain_file.FileEntity> get files => _files;

  FileProvider(this.getFilesUseCase);

  Future<void> fetchFiles(String taskId) async {
    final result = await getFilesUseCase(taskId);
    result.fold((failure) => null, (files) {
      _files = files;
      notifyListeners();
    });
  }
}
