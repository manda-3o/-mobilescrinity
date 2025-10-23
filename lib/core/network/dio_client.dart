// lib/core/network/dio_client.dart
import 'package:dio/dio.dart';
import 'package:scrinite/core/config/app_config.dart' as appConf;

class DioClient {
  final Dio dio;

  DioClient(this.dio) {
    dio.options.baseUrl = appConf.ApiConfig.baseUrl;
    dio.options.connectTimeout = const Duration(seconds: 5);
    dio.options.receiveTimeout = const Duration(seconds: 3);
  }
}
