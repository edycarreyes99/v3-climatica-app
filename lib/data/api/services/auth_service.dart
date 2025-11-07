import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/auth/send_otp_response.dart';
import 'package:v3_climatica_app/data/api/dtos/auth/verify_otp_response.dart';
import 'package:v3_climatica_app/domain/models/session_model.dart';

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

  Future<VerifyOtpResponse> verifyOtp(
    String countryCode,
    String phoneNumber,
    String codeOtp,
  ) async {
    try {
      final data = {
        'countryCode': countryCode,
        'phoneNumber': phoneNumber,
        'codeOtp': codeOtp,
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

      final json = response.data as Map<String, dynamic>;
      return VerifyOtpResponse.fromJson(json);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      throw Exception('Sync failed (HTTP $status): ${e.message}');
    } catch (e) {
      throw Exception('Parsing failed: $e');
    }
  }
}
