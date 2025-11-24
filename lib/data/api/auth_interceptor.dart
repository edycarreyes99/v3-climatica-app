import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';

class AuthInterceptor extends Interceptor {
  final AuthPreferences authPreferences;

  AuthInterceptor(this.authPreferences);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = authPreferences.getSession()?.token;

    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    options.headers.putIfAbsent('Content-Type', () => 'application/json');
    return handler.next(options);
  }
}
