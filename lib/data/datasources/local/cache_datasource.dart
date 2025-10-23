import 'package:scrinite/core/storage/local_storage.dart';

class CacheDataSource {
  final LocalStorage localStorage;

  CacheDataSource(this.localStorage);

  Future<void> saveUser(Map<String, dynamic> user) async {
    await localStorage.saveUser(user);
  }

  Future<Map<String, dynamic>?> getUser() async {
    return await localStorage.getUser();
  }

  Future<void> clearUser() async {
    await localStorage.clearUser();
  }
}
