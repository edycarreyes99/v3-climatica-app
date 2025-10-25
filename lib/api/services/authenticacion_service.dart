import 'dart:convert'; 
import 'package:v3_climatica_app/api/dtos/authentication/login_response.dart';
import 'package:http/http.dart' as http;

class AuthenticationService {
  final String baseUrl;

  AuthenticationService({required this.baseUrl});

  Future<LoginResponse> login(String userName, String password) async {
    final url = Uri.parse('$baseUrl/authentication/login');
    final body = jsonEncode({'userName': userName, 'password': password});

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final json = jsonDecode(response.body);
      final loginResponse = LoginResponse.fromJson(json);

      return loginResponse;
    } else {
      throw Exception('Login failed: ${response.statusCode} ${response.body}');
    }
  }
}
