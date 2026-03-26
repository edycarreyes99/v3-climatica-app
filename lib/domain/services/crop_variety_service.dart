import 'package:v3_climatica_app/data/db/repositories/crop_variety_repository.dart';
import 'package:v3_climatica_app/domain/models/crop_variety_model.dart';

class CropVarietyService {
  final CropVarietyRepository repository;

  CropVarietyService({required this.repository});

  Future<List<CropVarietyModel>> loadCropVarieties() async {
    final entities = await repository.getAll();
    return entities
        .map((e) => CropVarietyModel(
              cropVarietyId: e.cropVarietyId,
              cropId: e.cropId,
              name: e.name,
              status: e.status,
            ))
        .toList();
  }

  Future<List<CropVarietyModel>> getByCropId(int cropId) async {
    final entities = await repository.getAllByCropId(cropId);
    return entities
        .map((e) => CropVarietyModel(
              cropVarietyId: e.cropVarietyId,
              cropId: e.cropId,
              name: e.name,
              status: e.status,
            ))
        .toList();
  }

  Future<CropVarietyModel?> getCropVarietyById(int id) async {
    final entity = await repository.getById(id);
    if (entity == null) return null;
    return CropVarietyModel(
      cropVarietyId: entity.cropVarietyId,
      cropId: entity.cropId,
      name: entity.name,
      status: entity.status,
    );
  }
}
