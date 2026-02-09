import 'package:v3_climatica_app/data/db/repositories/pasture_manage_repository.dart';
import 'package:v3_climatica_app/domain/models/pasture_manage_model.dart';

class PastureManageService {
  final PastureManageRepository repository;

  PastureManageService({required this.repository});

  Future<List<PastureManageModel>> loadPastureManages(int pastureId) async {
    final entities = await repository.getByPastureId(pastureId);
    return entities
        .map((e) => PastureManageModel(
              pastureManageId: e.pastureManageId,
              pastureId: e.pastureId,
              pastureTypeManageId: e.pastureTypeManageId,
              description: e.description,
              position: e.position,
            ))
        .toList();
  }
}
