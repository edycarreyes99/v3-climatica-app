import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_nutrition_entity.dart';

@dao
abstract class PastureNutritionDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<PastureNutritionEntity> list);

  @Query('SELECT * FROM PastureNutrition')
  Future<List<PastureNutritionEntity>> getAll();

  @Query('SELECT * FROM PastureNutrition WHERE pastureId = :pastureId')
  Future<List<PastureNutritionEntity>> getByPastureId(int pastureId);

  @Query('DELETE FROM PastureNutrition')
  Future<void> clear();

  @transaction
  Future<void> syncPastureNutrition(List<PastureNutritionEntity> list) async {
    await clear();
    await insertAll(list);
  }
}
