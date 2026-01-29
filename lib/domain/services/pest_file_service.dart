import 'package:v3_climatica_app/data/db/repositories/pest_file_repository.dart';
import 'package:v3_climatica_app/domain/models/pest_file_model.dart';

class PestFileService {
  final PestFileRepository pestFileRepository;

  PestFileService({required this.pestFileRepository});

  Future<List<PestFileModel>> loadPestFiles() async {
    try {
      final entities = await pestFileRepository.getAll();
      return entities.map((e) {
        return PestFileModel(pestId: e.pestId, fileId: e.fileId, imageUrl: e.imageUrl);
      }).toList();
    } catch (error) {
      rethrow;
    }
  }

  Future<List<PestFileModel>> loadAllByPestId(int pestId) async {
    try {
      final entities = await pestFileRepository.getAllByPestId(pestId);
      return entities.map((e) {
        return PestFileModel(pestId: e.pestId, fileId: e.fileId, imageUrl: e.imageUrl);
      }).toList();
    } catch (error) {
      rethrow;
    }
  }
}
