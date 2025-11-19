import 'package:dio/dio.dart';
import 'package:v3_climatica_app/core/enums/user_type_enum.dart';
import 'package:v3_climatica_app/data/api/dtos/user_type/update_my_user_type_request_payload.dart';
import 'package:v3_climatica_app/data/api/dtos/user_type/update_my_user_type_response.dart';
import 'package:v3_climatica_app/data/api/dtos/user_type/user_types_response.dart';

class UserTypeService {
  final Dio dio;

  UserTypeService({required this.dio});

  Future<UpdateMyUserTypeResponse> updateMyUserType(
    UserTypeEnum newUserType,
  ) async {
    try {
      final UpdateMyUserTypeRequestPayload userTypePayload =
          UpdateMyUserTypeRequestPayload(userType: newUserType);
      final response = await dio.put(
        '/userType/updateMyUserType',
        data: userTypePayload.toJson(),
      );

      return UpdateMyUserTypeResponse.fromJson(response.data);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw Exception("Failed to load data (HTTP $status): ${error.message}");
    } catch (error) {
      throw Exception("Parsing failed $error");
    }
  }

  Future<UserTypesResponse> syncUserTypes() async {
    try {
      final response = await dio.get('/userType/syncUserTypes');
      return UserTypesResponse.fromJson(response.data);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      throw Exception('Error fetching user types (HTTP $status): ${e.message}');
    } catch (e) {
      throw Exception('Parsing failed: $e');
    }
  }
}
