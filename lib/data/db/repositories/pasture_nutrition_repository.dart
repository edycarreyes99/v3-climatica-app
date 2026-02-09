import 'package:v3_climatica_app/data/db/dao/pasture_nutrition_dao.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_nutrition_entity.dart';

class PastureNutritionRepository {
  final PastureNutritionDao _dao;

  PastureNutritionRepository(this._dao);

  Future<List<PastureNutritionEntity>> getAll() {
    return _dao.getAll();
  }

  Future<List<PastureNutritionEntity>> getByPastureId(int pastureId) {
    return _dao.getByPastureId(pastureId);
  }

  Future<void> syncPastureNutrition(List<PastureNutritionEntity> list) async {
    return _dao.syncPastureNutrition(list);
  }
}
