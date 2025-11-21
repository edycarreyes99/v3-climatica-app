import 'package:v3_climatica_app/data/api/dtos/crop/crop_sync_response.dart';
import 'package:v3_climatica_app/data/api/services/crop_service.dart';

class CropController {
  final CropService api;

  CropController({required this.api});

  Future<CropSyncResponse> syncCrop() async {
    try {
      final result = await api.syncCrop();
      return result;
    } catch (e) {
      rethrow;
    }
  }
}
