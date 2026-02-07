import 'package:v3_climatica_app/data/db/repositories/pasture_file_repository.dart';
import 'package:v3_climatica_app/domain/models/pasture_file_model.dart';

class PastureFileService {
  final PastureFileRepository repository;

  PastureFileService({required this.repository});

  Future<List<PastureFileModel>> loadPastureFiles(int pastureId) async {
    final entities = await repository.getByPastureId(pastureId);
    return entities
        .map((e) => PastureFileModel(
              pastureId: e.pastureId,
              fileId: e.fileId,
              imageUrl: e.imageUrl,
            ))
        .toList();
  }
}
