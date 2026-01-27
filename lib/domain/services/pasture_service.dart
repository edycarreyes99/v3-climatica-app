import 'package:v3_climatica_app/data/db/repositories/pasture_repository.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';

class PastureService {
  final PastureRepository pastureRepository;

  PastureService({required this.pastureRepository});

  /// Loads pasture data from the local database and maps it to domain models.
  Future<List<PastureModel>> loadPasture() async {
    final entities = await pastureRepository.getAll();

    return entities.map((e) {
      return PastureModel(
        pastureId: e.pastureId,
        name: e.name,
        iconUrl: e.iconUrl,
        status: e.status,
        thumbnail: e.thumbnail
      );
    }).toList();
  }

  Future<List<PastureModel>> loadUserPasture(int userId) async {
    final entities = await pastureRepository.getPastureByUserId(userId);

    return entities.map((e) {
      return PastureModel(
        pastureId: e.pastureId,
        name: e.name,
        iconUrl: e.iconUrl,
        status: e.status,
        thumbnail: e.thumbnail
      );
    }).toList();
  }
}
