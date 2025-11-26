import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/user/update_user_information_response.dart';
import 'package:v3_climatica_app/data/api/dtos/user/update_user_interest_response.dart';

class UserService {
  final Dio dio;

  UserService({required this.dio});

  Future<UpdateInformationResponse> updateUserInformation(
    int userTypeId,
    int userOnboardingState,
  ) async {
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
