import 'package:v3_climatica_app/data/db/repositories/pasture_use_repository.dart';
import 'package:v3_climatica_app/domain/models/pasture_use_model.dart';

class PastureUseService {
  final PastureUseRepository repository;

  PastureUseService({required this.repository});

  Future<List<PastureUseModel>> loadPastureUses() async {
    final entities = await repository.getAll();
    return entities
        .map((e) => PastureUseModel(
              pastureUseId: e.pastureUseId,
              name: e.name,
              status: e.status,
            ))
        .toList();
  }
}
