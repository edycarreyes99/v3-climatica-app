import 'package:v3_climatica_app/data/db/repositories/farm_crop_repository.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/farm_crop_model.dart';

class FarmCropService {
  final FarmCropRepository farmCropRepository;

  FarmCropService({required this.farmCropRepository});

  Future<List<FarmCropModel>> loadFarmCrops() async {
    final farmCropEntities = await farmCropRepository.getAll();

    return farmCropEntities
        .map((fc) => FarmCropModel(farmId: fc.farmId, cropId: fc.cropId))
        .toList();
  }

  Future<List<CropModel>> loadFarmCropsByFarmId(int farmId) async {
    final entities = await farmCropRepository.getFarmCropByFarmId(farmId);

    return entities.map((e) {
      return CropModel(
        cropId: e.cropId,
        name: e.name,
        homologation: e.homologation,
        iconUrl: e.iconUrl,
        status: e.status,
        scientificallyName: e.scientificallyName,
        minTemp: e.minTemp,
        maxTemp: e.maxTemp,
        minRh: e.minRh,
        maxRh: e.maxRh,
        minPrecipitation: e.minPrecipitation,
        maxPrecipitation: e.maxPrecipitation,
        minElevation: e.minElevation,
        maxElevation: e.maxElevation,
        minSlope: e.minSlope,
        maxSlope: e.maxSlope,
        minSoilDepth: e.minSoilDepth,
        cultivationFrequencyId: e.cultivationFrequencyId,
      );
    }).toList();
  }
}
