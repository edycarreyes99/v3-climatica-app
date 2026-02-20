import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/user/update_phone_number_item_response.dart';

class ProfileController {
  final Dio dio;

  ProfileController({required this.dio});

  /// Updates the user's phone number.
  Future<UpdatePhoneNumberItemResponse> updatePhoneNumber({
    required String phoneNumber,
  }) async {
    try {
      final data = {
        'phoneNumber': phoneNumber,
      };

      final response = await dio.put(
        '/profile/updatePhoneNumber',
        data: data,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      return UpdatePhoneNumberItemResponse.fromJson(response.data);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      throw Exception('Request failed (HTTP $status): ${e.message}');
    } catch (e) {
      throw Exception('Parsing failed: $e');
    }
  }
}
