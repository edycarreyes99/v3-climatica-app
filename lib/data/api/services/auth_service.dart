import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/auth/send_otp_response.dart';

class AuthService {
  final Dio dio;

  AuthService({required this.dio});

  Future<SendOtpResponse> sendOtp(
    String countryCode,
    String phoneNumber,
  ) async {
    try {
      final data = {'countryCode': countryCode, 'phoneNumber': phoneNumber};

      final response = await dio.post(
        '/authentication/sendOtp',
        data: data,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      final json = response.data as Map<String, dynamic>;
      return SendOtpResponse.fromJson(json);
      
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      throw Exception('Sync failed (HTTP $status): ${e.message}');
    } catch (e) {
      throw Exception('Parsing failed: $e');
    }
  }

  static Future<String?> verifyOtp(
    String countryCode,
    String phone,
    String otp,
  ) async {
    await Future.delayed(const Duration(seconds: 1));
    if (otp == '444444') return 'FAKE_TOKEN_444444'; // simulate valid token
    return null;
  }
}
