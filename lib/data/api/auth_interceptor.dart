import 'package:dio/dio.dart';
import 'package:v3_climatica_app/shared_preferences.dart';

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
