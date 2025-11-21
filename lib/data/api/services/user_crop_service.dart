import 'package:dio/dio.dart';
import 'package:v3_climatica_app/data/api/dtos/user_crop/user_crop_sync_response.dart';

class UserCropService {
  final Dio dio;

  UserCropService({required this.dio});

  Future<UserCropSyncResponse> syncUserCrop() async {
    try {
      final response = await dio.get(
        '/usercrop/syncUserCrop/',
        options: Options(headers: {'Accept': 'application/json'}),
      );

      return UserCropSyncResponse.fromJson(response.data);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      throw Exception('UserCrop sync failed (HTTP ${status}): ${e.message}');
    } catch (e) {
      throw Exception('UserCrop parsing failed: ${e}');
    }
  }
}
