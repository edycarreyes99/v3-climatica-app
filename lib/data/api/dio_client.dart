import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'auth_interceptor.dart';

class DioClient {
  final Dio dio;

    DioClient(AuthPreferences authPreferences, String baseUrl)
      : dio = Dio(
          BaseOptions(
            baseUrl: baseUrl,
            // ⏱️ Config the timeout global
            connectTimeout: const Duration(seconds: 3), 
            receiveTimeout: const Duration(seconds: 3),
            sendTimeout: const Duration(seconds: 3),    
          ),
        ) {
    // interceptor for managing auth tokens
    dio.interceptors.add(AuthInterceptor(authPreferences));
  }
}