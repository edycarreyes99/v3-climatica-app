import 'package:v3_climatica_app/data/api/dtos/pasture/pasture_sync_response.dart';
import 'package:v3_climatica_app/data/api/services/pasture_service.dart';

class PastureController {
  final PastureService api;

  PastureController({required this.api});

  Future<PastureSyncResponse> syncPasture() async {
    try {
      final result = await api.syncPasture();
      return result;
    } catch (e) {
      rethrow;
    }
  }
}
