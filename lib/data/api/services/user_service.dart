import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/user/update_my_user_type_response.dart';
import 'package:v3_climatica_app/data/api/dtos/user/update_user_interest_response.dart';

class UserService {
  final Dio dio;

  UserService({required this.dio});

  Future<UpdateMyUserTypeResponse> updateMyUserType(int newUserType) async {
    try {
      final data = {'userTypeId': newUserType};

      final response = await dio.put(
        '/user/updateMyUserType',
        data: data,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      return UpdateMyUserTypeResponse.fromJson(response.data);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw Exception("Failed to load data (HTTP $status): ${error.message}");
    } catch (error) {
      throw Exception("Parsing failed $error");
    }
  }

  Future<UpdateUserInterestResponse> updateUserInterest(
    List<int> cropIds,
    List<int> livestockIds,
    List<int> pastureIds,
  ) async {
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
      throw Exception("Failed to load data (HTTP $status): ${error.message}");
    } catch (error) {
      throw Exception("Parsing failed $error");
    }
  }
}
