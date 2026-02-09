import 'package:v3_climatica_app/data/db/repositories/farm_pasture_repository.dart';
import 'package:v3_climatica_app/domain/models/farm_pasture_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';

class FarmPastureService {
  final FarmPastureRepository farmPastureRepository;

  FarmPastureService({required this.farmPastureRepository});

  Future<List<FarmPastureModel>> loadFarmPastures() async {
    final farmPastureEntities = await farmPastureRepository.getAll();

    return farmPastureEntities
        .map(
          (fc) => FarmPastureModel(farmId: fc.farmId, pastureId: fc.pastureId),
        )
        .toList();
  }

  Future<List<PastureModel>> loadFarmPasturesByFarmId(int farmId) async {
    final entities = await farmPastureRepository.getFarmPastureByFarmId(farmId);

    return entities.map((e) {
      return PastureModel(
        pastureId: e.pastureId,
        name: e.name,
        iconUrl: e.iconUrl,
        thumbnail: e.thumbnail,
        status: e.status,
        scientificallyName: e.scientificallyName,
        pastureClassificationId: e.pastureClassificationId,
        pastureCycleId: e.pastureCycleId,
        minHarvestDay: e.minHarvestDay,
        maxHarvestDay: e.maxHarvestDay,
        minCarryingCapacity: e.minCarryingCapacity,
        maxCarryingCapacity: e.maxCarryingCapacity,
        minYield: e.minYield,
        maxYield: e.maxYield,
        minTemp: e.minTemp,
        maxTemp: e.maxTemp,
        minRh: e.minRh,
        maxRh: e.maxRh,
        minPrecip: e.minPrecip,
        maxPrecip: e.maxPrecip,
        minElev: e.minElev,
        maxElev: e.maxElev,
      );
    }).toList();
  }
}
