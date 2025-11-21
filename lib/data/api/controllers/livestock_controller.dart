import 'package:v3_climatica_app/data/api/dtos/livestock/livestock_sync_response.dart';
import 'package:v3_climatica_app/data/api/services/livestock_service.dart';

class LivestockController {
  final LivestockService api;

  LivestockController({required this.api});

  Future<LivestockSyncResponse> syncLivestock() async {
    try {
      final result = await api.syncLivestock();
      return result;
    } catch (e) {
      rethrow;
    }
  }
}
