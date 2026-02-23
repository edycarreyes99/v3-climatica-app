import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:v3_climatica_app/data/api/dtos/user/update_phone_number_item_response.dart';
import 'package:v3_climatica_app/data/api/dtos/user/update_user_information_response.dart';
import 'package:v3_climatica_app/data/api/dtos/user/update_user_interest_response.dart';
import 'package:v3_climatica_app/data/api/dtos/user/update_user_profile_response.dart';
import 'package:v3_climatica_app/data/api/dtos/user/upload_image_to_cdn_response.dart';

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
    required bool updateFavorite,
    required List<int> cropIds,
    required List<int> livestockIds,
    required List<int> pastureIds,
  }) async {
    try {
      final data = {
        'updateFavorite': updateFavorite,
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

  Future<UploadImageToCdnResponse> uploadImageToCdn(File file) async {
    try {
      final formData = FormData.fromMap({
        'field': await MultipartFile.fromFile(
          file.path,
          filename: file.path.split('/').last,
        ),
      });

      final cdnBaseUrl = dotenv.env['CDN_BASE_URL']!;
      final cdnImagesController = dotenv.env['CDN_IMAGES_CONTROLLER']!;

      final response = await dio.post(
        '$cdnBaseUrl/$cdnImagesController',
        data: formData,
        options: Options(
          responseType: ResponseType.plain,
          headers: {'Accept': 'application/json'},
        ),
      );

      return UploadImageToCdnResponse.fromJson(jsonDecode(response.data));
    } catch (e) {
      throw Exception("Error uploading to CDN: $e");
    }
  }

  Future<UpdateUserProfileResponse> updateUserProfile({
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
        '/user/updateUserProfile',
        data: data,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      return UpdateUserProfileResponse.fromJson(response.data);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw Exception(
        "Failed to update profile (HTTP $status): ${error.message}",
      );
    } catch (error) {
      throw Exception("Parsing failed: $error");
    }
  }

  Future<UpdatePhoneNumberItemResponse> updatePhoneNumber({
    required String phoneNumber,
  }) async {
    try {
      final data = {'phoneNumber': phoneNumber};

      final response = await dio.put(
        '/user/updateUserPhoneNumber',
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
