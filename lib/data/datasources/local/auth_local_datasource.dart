import 'package:scrinite/core/storage/secure_storage.dart';

class AuthLocalDataSource {
  final SecureStorage secureStorage;

  AuthLocalDataSource(this.secureStorage);

  Future<void> saveToken(String token) async {
    await secureStorage.saveToken(token);
  }

  Future<String?> getToken() async {
    return await secureStorage.getToken();
  }

  Future<void> deleteToken() async {
    await secureStorage.deleteToken();
  }
}
