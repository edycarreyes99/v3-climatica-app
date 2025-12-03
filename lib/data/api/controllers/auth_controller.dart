import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/auth/get_session_response.dart';
import 'package:v3_climatica_app/data/api/dtos/auth/send_otp_response.dart';
import 'package:v3_climatica_app/data/api/dtos/auth/verify_otp_response.dart';

class AuthController {
  final Dio dio;

  AuthController({required this.dio});

  /// Sends OTP code to the specified phone number.
  Future<SendOtpResponse> sendOtp({
    required String countryCode,
    required String phone,
  }) async {
    try {
      final data = {
        'countryCode': countryCode,
        'phoneNumber': phone,
      };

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

      return SendOtpResponse.fromJson(response.data);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      throw Exception('Request failed (HTTP $status): ${e.message}');
    } catch (e) {
      throw Exception('Parsing failed: $e');
    }
  }

  /// Verifies OTP code for the specified phone number.
  Future<VerifyOtpResponse> verifyOtp({
    required String countryCode,
    required String phone,
    required String code,
  }) async {
    try {
      final data = {
        'countryCode': countryCode,
        'phoneNumber': phone,
        'codeOtp': code,
      };

      final response = await dio.post(
        '/authentication/verifyOtp',
        data: data,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      return VerifyOtpResponse.fromJson(response.data);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      throw Exception('Request failed (HTTP $status): ${e.message}');
    } catch (e) {
      throw Exception('Parsing failed: $e');
    }
  }

  Future<GetSessionResponse> getSession() async {
    try {
      final response = await dio.get(
        '/authentication/getSession',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      return GetSessionResponse.fromJson(response.data);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      throw Exception('Request failed (HTTP $status): ${e.message}');
    } catch (e) {
      throw Exception('Parsing failed: $e');
    }
  }

}
