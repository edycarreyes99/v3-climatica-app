import 'package:v3_climatica_app/data/db/repositories/pest_crop_repository.dart';
import 'package:v3_climatica_app/domain/models/pest_crop_model.dart';

class PestCropService {
  final PestCropRepository pestCropRepository;

  PestCropService({required this.pestCropRepository});

  Future<List<PestCropModel>> loadPestCrops() async {
    try {
      final entities = await pestCropRepository.getAll();
      return entities.map((e) {
        return PestCropModel(
          pestId: e.pestId,
          cropId: e.cropId,
        );
      }).toList();
    } catch (error) {
      rethrow;
    }
  }

  Future<List<PestCropModel>> loadAllByPestId(int pestId) async {
    try {
      final entities = await pestCropRepository.getAll();
      return entities.map((e) {
        return PestCropModel(
          pestId: e.pestId,
          cropId: e.cropId,
        );
      }).toList();
    } catch (error) {
      rethrow;
    }
  }

}
