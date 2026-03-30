import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/crop_variety_entity.dart';

@dao
abstract class CropVarietyDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<CropVarietyEntity> list);

  @Query('DELETE FROM CropVariety')
  Future<void> clear();

  @transaction
  Future<void> syncCropVariety(List<CropVarietyEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM CropVariety')
  Future<List<CropVarietyEntity>> getAll();

  @Query('SELECT * FROM CropVariety WHERE cropId = :cropId')
  Future<List<CropVarietyEntity>> getAllByCropId(int cropId);

  @Query('SELECT * FROM CropVariety WHERE cropVarietyId = :id')
  Future<CropVarietyEntity?> getById(int id);
}
