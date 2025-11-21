import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/user_livestock/user_livestock_sync_response.dart';

class UserLivestockService {
  final Dio dio;

  UserLivestockService({required this.dio});

  Future<UserLivestockSyncResponse> syncUserLivestock() async {
    try {
      final response = await dio.get(
        '/userlivestock/syncUserLivestock/',
        options: Options(headers: {'Accept': 'application/json'}),
      );

      return UserLivestockSyncResponse.fromJson(response.data);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      throw Exception('UserLivestock sync failed (HTTP ${status}): ${e.message}');
    } catch (e) {
      throw Exception('UserLivestock parsing failed: ${e}');
    }
  }
}
