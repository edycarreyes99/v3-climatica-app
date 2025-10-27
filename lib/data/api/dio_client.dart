import 'package:dio/dio.dart';
import 'package:v3_climatica_app/shared_preferences.dart';
import 'auth_interceptor.dart';

class DioClient {
  final Dio dio;

  DioClient(AuthPreferences authPreferences, String baseUrl)
      : dio = Dio(BaseOptions(baseUrl: baseUrl)) {
    dio.interceptors.add(AuthInterceptor(authPreferences));
  }
}