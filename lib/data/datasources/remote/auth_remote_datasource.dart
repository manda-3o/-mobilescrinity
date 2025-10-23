// lib/data/datasources/remote/auth_remote_datasource.dart
import 'package:scrinite/core/network/dio_client.dart';
import 'package:scrinite/data/models/user_model.dart';
import 'package:scrinite/core/config/app_config.dart' as appConf;

class AuthRemoteDataSource {
  final DioClient dioClient;

  AuthRemoteDataSource(this.dioClient);

  Future<UserModel> login(String email, String password) async {
    if (appConf.ApiConfig.useMock) {
      return UserModel.fromJson({
        'id': 'user_1',
        'name': 'Local User',
        'email': email,
      });
    }
    final response = await dioClient.dio.post(
      '${appConf.ApiConfig.baseUrl}/auth/login',
      data: {'email': email, 'password': password},
    );
    return UserModel.fromJson(response.data);
  }

  Future<UserModel> signInWithGoogle() async {
    if (appConf.ApiConfig.useMock) {
      return UserModel.fromJson({
        'id': 'user_1',
        'name': 'Google User',
        'email': 'google@example.com'
      });
    }
    final response = await dioClient.dio.get(appConf.ApiConfig.googleAuthUrl);
    return UserModel.fromJson(response.data);
  }

  Future<UserModel> signInWithFacebook() async {
    if (appConf.ApiConfig.useMock) {
      return UserModel.fromJson({
        'id': 'user_1',
        'name': 'Facebook User',
        'email': 'facebook@example.com'
      });
    }
    final response = await dioClient.dio.get(appConf.ApiConfig.facebookAuthUrl);
    return UserModel.fromJson(response.data);
  }

  Future<UserModel> signInWithGitHub() async {
    if (appConf.ApiConfig.useMock) {
      return UserModel.fromJson({
        'id': 'user_1',
        'name': 'GitHub User',
        'email': 'github@example.com'
      });
    }
    final response = await dioClient.dio.get(appConf.ApiConfig.githubAuthUrl);
    return UserModel.fromJson(response.data);
  }
}
