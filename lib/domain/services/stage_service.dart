import 'package:v3_climatica_app/data/db/repositories/stage_repository.dart';
import 'package:v3_climatica_app/domain/models/stage_model.dart';

class StageService {
  final StageRepository repository;

  StageService({required this.repository});

  Future<List<StageModel>> loadStages() async {
    final entities = await repository.getAll();
    return entities
        .map((e) => StageModel(
              stageId: e.stageId,
              name: e.name,
              status: e.status,
            ))
        .toList();
  }
}
