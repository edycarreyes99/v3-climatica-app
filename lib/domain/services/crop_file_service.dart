import 'package:v3_climatica_app/data/db/repositories/crop_file_repository.dart';
import 'package:v3_climatica_app/domain/models/crop_file_model.dart';

class CropFileService {
  final CropFileRepository repository;

  CropFileService({required this.repository});

  Future<List<CropFileModel>> loadCropFiles(int cropId) async {
    final entities = await repository.getAllByCropId(cropId);
    return entities
        .map((e) => CropFileModel(
              cropId: e.cropId,
              fileId: e.fileId,
              imageUrl: e.imageUrl,
            ))
        .toList();
  }
}
