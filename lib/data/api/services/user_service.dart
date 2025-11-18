import 'package:dio/dio.dart';
import 'package:v3_climatica_app/core/enums/user_type_enum.dart';
import 'package:v3_climatica_app/data/api/dtos/user/update_my_user_type_request_payload.dart';
import 'package:v3_climatica_app/data/api/dtos/user/update_my_user_type_response.dart';

class UserService {
  final Dio dio;

  UserService({required this.dio});

  Future<UpdateMyUserTypeResponse> updateMyUserType(
    UserTypeEnum newUserType,
  ) async {
    try {
      final UpdateMyUserTypeRequestPayload userTypePayload =
          UpdateMyUserTypeRequestPayload(userType: newUserType);
      final response = await dio.put(
        '/users/updateMyUserType',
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
}
