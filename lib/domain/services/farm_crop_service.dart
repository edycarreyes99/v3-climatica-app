import 'package:v3_climatica_app/data/db/repositories/farm_crop_repository.dart';
import 'package:v3_climatica_app/domain/models/farm_crop_model.dart';

class FarmCropService {
  final FarmCropRepository farmCropRepository;

  FarmCropService({required this.farmCropRepository});

  Future<List<FarmCropModel>> loadFarmCrops() async {
    final farmCropEntities = await farmCropRepository.getAll();

    return farmCropEntities
        .map(
          (fc) => FarmCropModel(
            farmCropId: fc.farmCropId,
            farmId: fc.farmId,
            cropId: fc.cropId,
            cropVarietyId: fc.cropVarietyId,
          ),
        )
        .toList();
  }
}
