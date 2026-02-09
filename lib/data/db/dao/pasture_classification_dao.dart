import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_classification_entity.dart';

@dao
abstract class PastureClassificationDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<PastureClassificationEntity> list);

  @Query('SELECT * FROM PastureClassification')
  Future<List<PastureClassificationEntity>> getAll();

  @Query('DELETE FROM PastureClassification')
  Future<void> clear();

  @transaction
  Future<void> syncPastureClassification(List<PastureClassificationEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM PastureClassification WHERE pastureClassificationId = :pastureClassificationId')
  Future<PastureClassificationEntity?> getById(int pastureClassificationId);
}
