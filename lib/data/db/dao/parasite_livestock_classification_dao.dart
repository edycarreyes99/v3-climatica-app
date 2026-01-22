import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_livestock_classification_entity.dart';

@dao
abstract class ParasiteLivestockClassificationDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<ParasiteLivestockClassificationEntity> list);

  @Query('SELECT * FROM ParasiteLivestockClassification')
  Future<List<ParasiteLivestockClassificationEntity>> getAll();

  @Query('DELETE FROM ParasiteLivestockClassification')
  Future<void> clear();

  @transaction
  Future<void> syncParasiteLivestockClassification(
    List<ParasiteLivestockClassificationEntity> list,
  ) async {
    await clear();
    await insertAll(list);
  }
}
