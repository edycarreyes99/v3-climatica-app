import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_crop_entity.dart';

@dao
abstract class FarmCropDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<FarmCropEntity> farmCrops);

  @Query('SELECT * FROM FarmCrop')
  Future<List<FarmCropEntity>> getAll();

  @Query('DELETE FROM FarmCrop')
  Future<void> clear();

  @transaction
  Future<void> syncFarmCrop(List<FarmCropEntity> farmCrops) async {
    await clear();
    await insertAll(farmCrops);
  }

  @Query('''
  SELECT DISTINCT c.*
  FROM Crop c
  INNER JOIN FarmCrop fc ON c.cropId = fc.cropId
  WHERE fc.farmId = :farmId
  ''')
  Future<List<CropEntity>> getFarmCropByFarmId(int farmId);
  
}
