import 'package:dio/dio.dart';

class AuthService {
  final Dio dio;

  AuthService({required this.dio});

  Future<bool> sendOtp(String countryCode, String phoneNumber) async {
    try {
  
      final data = {'countryCode': countryCode, 'phoneNumber': phoneNumber};

      final response = await dio.post('/authentication/sendOtp',
        data: data,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );
      if (response.statusCode == 200) {
        final success = response.data['success'] == true;
        return success;
      } else {
        return false;
      }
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
