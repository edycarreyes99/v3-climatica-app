import 'package:v3_climatica_app/data/db/repositories/disease_crop_file_repository.dart';
import 'package:v3_climatica_app/domain/models/disease_crop_file_model.dart';

class DiseaseCropFileService {
  final DiseaseCropFileRepository diseaseCropFileRepository;

  DiseaseCropFileService({required this.diseaseCropFileRepository});

  Future<List<DiseaseCropFileModel>> loadDiseaseCropFiles() async {
    try {
      final entities = await diseaseCropFileRepository.getAll();
      return entities.map((e) {
        return DiseaseCropFileModel(
          diseaseCropId: e.diseaseCropId,
          fileId: e.fileId,
          imageUrl: e.imageUrl,
        );
      }).toList();
    } catch (error) {
      rethrow;
    }
  }

  Future<List<DiseaseCropFileModel>> loadDiseaseCropFilesById(int diseaseCropId) async {
    try {
      final entities = await diseaseCropFileRepository.getAllByDiseaseCropId(diseaseCropId);
      return entities
          .map(
            (e) => DiseaseCropFileModel(
              diseaseCropId: e.diseaseCropId,
              fileId: e.fileId,
              imageUrl: e.imageUrl,
            ),
          )
          .toList();
    } catch (error) {
      rethrow;
    }
  }
}
