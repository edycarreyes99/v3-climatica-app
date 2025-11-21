import 'package:v3_climatica_app/data/api/dtos/user_pasture/user_pasture_sync_response.dart';
import 'package:v3_climatica_app/data/api/services/user_pasture_service.dart';

class UserPastureController {
  final UserPastureService api;

  UserPastureController({required this.api});

  Future<UserPastureSyncResponse> syncUserPasture() async {
    try {
      final result = await api.syncUserPasture();
      return result;
    } catch (e) {
      rethrow;
    }
  }
}
