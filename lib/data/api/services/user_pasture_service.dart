import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/user_pasture/user_pasture_sync_response.dart';

class UserPastureService {
  final Dio dio;

  UserPastureService({required this.dio});

  Future<UserPastureSyncResponse> syncUserPasture() async {
    try {
      final response = await dio.get(
        '/userpasture/syncUserPasture/',
        options: Options(headers: {'Accept': 'application/json'}),
      );

      return UserPastureSyncResponse.fromJson(response.data);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      throw Exception('UserPasture sync failed (HTTP ${status}): ${e.message}');
    } catch (e) {
      throw Exception('UserPasture parsing failed: ${e}');
    }
  }
}
