import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/crop_practice_entity.dart';

@dao
abstract class CropPracticeDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<CropPracticeEntity> list);

  @Query('DELETE FROM CropPractice')
  Future<void> clear();

  @transaction
  Future<void> syncCropPractice(List<CropPracticeEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM CropPractice')
  Future<List<CropPracticeEntity>> getAll();

  @Query('SELECT * FROM CropPractice WHERE cropId = :cropId ORDER BY position ASC')
  Future<List<CropPracticeEntity>> getAllByCropId(int cropId);
}
