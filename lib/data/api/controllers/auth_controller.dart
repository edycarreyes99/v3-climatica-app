import 'package:v3_climatica_app/data/api/dtos/auth/send_otp_response.dart';
import 'package:v3_climatica_app/data/api/dtos/auth/verify_otp_response.dart';
import 'package:v3_climatica_app/data/api/services/auth_service.dart';

class AuthController {
  final AuthService api;

  AuthController({required this.api});

  Future<SendOtpResponse> sendOtp({
    required String countryCode,
    required String phone,
  }) async {
    try {
      return await api.sendOtp(countryCode, phone);
    } catch (e) {
      rethrow;
    }
  }

  Future<VerifyOtpResponse> verifyOtp({
    required String countryCode,
    required String phone,
    required String code
  }) async {
    try {
      return await api.verifyOtp(countryCode, phone,code);
    } catch (e) {
      rethrow;
    }
  }
  
}
