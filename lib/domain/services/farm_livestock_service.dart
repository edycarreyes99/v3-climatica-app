import 'package:v3_climatica_app/data/db/repositories/farm_livestock_repository.dart';
import 'package:v3_climatica_app/domain/models/farm_livestock_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';

class FarmLivestockService {
  final FarmLivestockRepository farmLivestockRepository;

  FarmLivestockService({required this.farmLivestockRepository});

  Future<List<FarmLivestockModel>> loadFarmLivestock() async {
    final farmLivestockEntities = await farmLivestockRepository.getAll();

    return farmLivestockEntities
        .map(
          (fc) => FarmLivestockModel(
            farmId: fc.farmId,
            livestockId: fc.livestockId,
          ),
        )
        .toList();
  }

  Future<List<LivestockModel>> loadFarmLivestockByFarmId(int farmId) async {
    final entities = await farmLivestockRepository.getFarmLivestockByFarmId(
      farmId,
    );

    return entities.map((e) {
      return LivestockModel(
        livestockId: e.livestockId,
        name: e.name,
        iconUrl: e.iconUrl,
        status: e.status,
        code: e.code,
        purposeId: e.purposeId,
        climateDescription: e.climateDescription,
      );
    }).toList();
  }
}
