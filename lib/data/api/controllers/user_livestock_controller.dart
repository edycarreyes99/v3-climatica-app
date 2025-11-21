import 'package:v3_climatica_app/data/api/dtos/user_livestock/user_livestock_sync_response.dart';
import 'package:v3_climatica_app/data/api/services/user_livestock_service.dart';

class UserLivestockController {
  final UserLivestockService api;

  UserLivestockController({required this.api});

  Future<UserLivestockSyncResponse> syncUserLivestock() async {
    try {
      final result = await api.syncUserLivestock();
      return result;
    } catch (e) {
      rethrow;
    }
  }
}
