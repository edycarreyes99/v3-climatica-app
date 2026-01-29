import 'package:v3_climatica_app/data/db/repositories/crop_disease_crop_repository.dart';
import 'package:v3_climatica_app/domain/models/crop_disease_crop_model.dart';

class CropDiseaseCropService {
  final CropDiseaseCropRepository cropDiseaseCropRepository;

  CropDiseaseCropService({required this.cropDiseaseCropRepository});

  Future<List<CropDiseaseCropModel>> loadCropDiseaseCrops() async {
    try {
      final entities = await cropDiseaseCropRepository.getAll();
      return entities.map((e) {
        return CropDiseaseCropModel(
          cropId: e.cropId,
          diseaseCropId: e.diseaseCropId,
        );
      }).toList();
    } catch (error) {
      rethrow;
    }
  }

  Future<List<CropDiseaseCropModel>> loadCropDiseaseCropsByDiseaseCropId(int diseaseCropId) async {
    try {
      final entities = await cropDiseaseCropRepository.getAllByDiseaseCropId(diseaseCropId);
      return entities.map((e) {
        return CropDiseaseCropModel(
          cropId: e.cropId,
          diseaseCropId: e.diseaseCropId,
        );
      }).toList();
    } catch (error) {
      rethrow;
    }
  }
}
