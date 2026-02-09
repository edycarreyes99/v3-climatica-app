import 'package:v3_climatica_app/data/db/repositories/pasture_pasture_use_repository.dart';
import 'package:v3_climatica_app/domain/models/pasture_pasture_use_model.dart';

class PasturePastureUseService {
  final PasturePastureUseRepository repository;

  PasturePastureUseService({required this.repository});

  Future<List<PasturePastureUseModel>> loadPasturePastureUses() async {
    final entities = await repository.getAll();
    return entities
        .map((e) => PasturePastureUseModel(
              pastureId: e.pastureId,
              pastureUseId: e.pastureUseId,
            ))
        .toList();
  }
}
