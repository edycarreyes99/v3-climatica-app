 
import 'package:v3_climatica_app/api/dtos/authentication/login_response.dart';
import 'package:v3_climatica_app/api/services/authenticacion_service.dart';

class AuthenticationController {
  final AuthenticationService api;

  AuthenticationController({required this.api});

  Future<LoginResponse> login(String userName, String password) async {
    try {
      return await api.login(userName, password);
    } catch (e) {
      // Aquí puedes manejar errores más detallados si quieres
      rethrow;
    }
  }
}
