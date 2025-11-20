import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/user_type/user_types_response.dart';

class UserTypeService {
  final Dio dio;

  UserTypeService({required this.dio});

  Future<UserTypesResponse> syncUserType() async {
    try {
      final response = await dio.get('/userType/syncUserType');
      return UserTypesResponse.fromJson(response.data);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      throw Exception('Error fetching user types (HTTP $status): ${e.message}');
    } catch (e) {
      throw Exception('Parsing failed: $e');
    }
  }
}
