import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_classification_entity.dart';

@dao
abstract class DiseaseLivestockClassificationDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<DiseaseLivestockClassificationEntity> list);

  @Query('SELECT * FROM DiseaseLivestockClassification')
  Future<List<DiseaseLivestockClassificationEntity>> getAll();

  @Query('DELETE FROM DiseaseLivestockClassification')
  Future<void> clear();

  @transaction
  Future<void> syncDiseaseLivestockClassification(
    List<DiseaseLivestockClassificationEntity> list,
  ) async {
    await clear();
    await insertAll(list);
  }
}
