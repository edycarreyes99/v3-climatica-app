import 'package:v3_climatica_app/data/db/repositories/livestock_repository.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';

class LivestockService {
  final LivestockRepository livestockRepository;

  LivestockService({required this.livestockRepository});

  /// Loads livestock from the local database and converts to domain models.
  Future<List<LivestockModel>> loadLivestock() async {
    final entities = await livestockRepository.getAll();

    return entities.map((e) {
      return LivestockModel(
        livestockId: e.livestockId,
        name: e.name,
        imageUrl: e.imageUrl,
        status: e.status,
      );
    }).toList();
  }

  Future<List<LivestockModel>> loadUserLivestock(int userId) async {
    final entities = await livestockRepository.getLivestockByUserId(userId);

    return entities.map((e) {
      return LivestockModel(
        livestockId: e.livestockId,
        name: e.name,
        imageUrl: e.imageUrl,
        status: e.status,
      );
    }).toList();
  }
}
