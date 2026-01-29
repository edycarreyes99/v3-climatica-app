import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/pest_crop_entity.dart';

@dao
abstract class PestCropDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<PestCropEntity> list);

  @Query('SELECT * FROM PestCrop')
  Future<List<PestCropEntity>> getAll();

  @Query('DELETE FROM PestCrop')
  Future<void> clear();

  @transaction
  Future<void> syncPestCrop(List<PestCropEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM PestCrop WHERE pestId = :pestId')
  Future<List<PestCropEntity>> getAllByPestId(int pestId);
}
