import 'dart:io';
import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/user/update_user_information_response.dart';
import 'package:v3_climatica_app/data/api/dtos/user/update_user_interest_response.dart';

class UserController {
  final Dio dio;

  UserController({required this.dio});

  /// Sends updated user metadata (type and onboarding state) to the backend.
  Future<UpdateInformationResponse> updateUserInformation({
    required int userTypeId,
    required int userOnboardingState,
  }) async {
    try {
      final data = {
        'userTypeId': userTypeId,
        'userOnboardingState': userOnboardingState,
      };

      final response = await dio.put(
        '/user/updateUserInformation',
        data: data,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      return UpdateInformationResponse.fromJson(response.data);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw Exception(
        "Failed to update user information (HTTP $status): ${error.message}",
      );
    } catch (error) {
      throw Exception("Parsing failed: $error");
    }
  }

  /// Sends user interest selections (crops, livestock, pasture) to the backend.
  Future<UpdateUserInterestResponse> updateUserInterest({
    required List<int> cropIds,
    required List<int> livestockIds,
    required List<int> pastureIds,
  }) async {
    try {
      final data = {
        'cropIds': cropIds,
        'livestockIds': livestockIds,
        'pastureIds': pastureIds,
      };

      final response = await dio.put(
        '/user/updateUserInterest',
        data: data,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      return UpdateUserInterestResponse.fromJson(response.data);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw Exception(
        "Failed to update user interest (HTTP $status): ${error.message}",
      );
    } catch (error) {
      throw Exception("Parsing failed: $error");
    }
  }

  Future<String?> uploadImageToCdn(File file) async {
    try {
      final formData = FormData.fromMap({
        'field': await MultipartFile.fromFile(
          file.path,
          filename: file.path.split('/').last,
        ),
      });

      final response = await dio.post(
        'http://10.5.5.9/prueba',
        data: formData,
        options: Options(headers: {'Accept': 'application/json'}),
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        return data['field'] as String?;
      }
      return null;
    } catch (e) {
      throw Exception("Error uploading to CDN: $e");
    }
  }

  Future<UpdateInformationResponse> updateProfile({
    required String firstName,
    required String lastName,
    required String? gender,
    required String? birthDate,
    required int? departmentId,
    required String? email,
    required String? dpi,
    required String? profileImageUrl,
  }) async {
    try {
      final data = {
        'firstName': firstName,
        'lastName': lastName,
        'gender': gender,
        'birthDate': birthDate,
        'departmentId': departmentId,
        'email': email,
        'dpi': dpi,
        'profileImageUrl': profileImageUrl,
      };

      final response = await dio.put(
        '/user/updateProfile',
        data: data,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      return UpdateInformationResponse.fromJson(response.data);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw Exception(
        "Failed to update profile (HTTP $status): ${error.message}",
      );
    } catch (error) {
      throw Exception("Parsing failed: $error");
    }
  }
}
