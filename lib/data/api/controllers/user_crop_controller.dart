import 'package:v3_climatica_app/data/api/dtos/user_crop/user_crop_sync_response.dart';
import 'package:v3_climatica_app/data/api/services/user_crop_service.dart';

class UserCropController {
  final UserCropService api;

  UserCropController({required this.api});

  Future<UserCropSyncResponse> syncUserCrop() async {
    try {
      final result = await api.syncUserCrop();
      return result;
    } catch (e) {
      rethrow;
    }
  }
}
