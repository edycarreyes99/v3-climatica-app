import 'package:v3_climatica_app/data/db/repositories/pasture_nutrition_repository.dart';
import 'package:v3_climatica_app/domain/models/pasture_nutrition_model.dart';

class PastureNutritionService {
  final PastureNutritionRepository repository;

  PastureNutritionService({required this.repository});

  Future<List<PastureNutritionModel>> loadPastureNutritions(int pastureId) async {
    final entities = await repository.getByPastureId(pastureId);
    return entities
        .map((e) => PastureNutritionModel(
              pastureNutritionId: e.pastureNutritionId,
              pastureId: e.pastureId,
              description: e.description,
              min: e.min,
              max: e.max,
              position: e.position,
            ))
        .toList();
  }
}
