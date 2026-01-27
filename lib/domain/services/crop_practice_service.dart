import 'package:v3_climatica_app/data/db/repositories/crop_practice_repository.dart';
import 'package:v3_climatica_app/domain/models/crop_practice_model.dart';

class CropPracticeService {
  final CropPracticeRepository repository;

  CropPracticeService({required this.repository});

  Future<List<CropPracticeModel>> getByCropId(int cropId) async {
    final entities = await repository.getAllByCropId(cropId);
    return entities
        .map((e) => CropPracticeModel(
              cropPracticeId: e.cropPracticeId,
              cropId: e.cropId,
              stageId: e.stageId,
              position: e.position,
              description: e.description,
            ))
        .toList();
  }
}
