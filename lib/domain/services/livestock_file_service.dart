import 'package:v3_climatica_app/data/db/repositories/livestock_file_repository.dart';
import 'package:v3_climatica_app/domain/models/livestock_file_model.dart';

class LivestockFileService {
  final LivestockFileRepository livestockFileRepository;

  LivestockFileService({required this.livestockFileRepository});

  Future<List<LivestockFileModel>> loadLivestockFiles() async {
    final entities = await livestockFileRepository.getAll();
    return entities
        .map(
          (e) => LivestockFileModel(
            livestockId: e.livestockId,
            fileId: e.fileId,
            imageUrl: e.imageUrl,
          ),
        )
        .toList();
  }
}
