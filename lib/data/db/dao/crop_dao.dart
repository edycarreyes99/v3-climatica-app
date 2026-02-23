import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/crop_entity.dart';

@dao
abstract class CropDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<CropEntity> list);

  /// Clears all stored crop data.
  @Query('DELETE FROM Crop')
  Future<void> clear();

  @transaction
  Future<void> syncCrop(List<CropEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM Crop WHERE cropId = :cropId')
  Future<CropEntity?> getById(int cropId);

  @Query('SELECT * FROM Crop ORDER BY cropId ASC')
  Future<List<CropEntity>> getAll();

  @Query('''
  SELECT c.*
  FROM Crop c
  INNER JOIN UserCrop uc 
    ON c.cropId = uc.cropId
  WHERE uc.userId = :userId
  ''')
  Future<List<CropEntity>> getCropByUserId(int userId);

  @Query('SELECT * FROM Crop WHERE homologation IS NOT NULL ORDER BY cropId ASC')
  Future<List<CropEntity>> getAllMarketPrice();

  @Query('SELECT * FROM Crop WHERE cropId IN (:ids)')
  Future<List<CropEntity>> getAllByIds(List<int> ids);

  @Query('''
  SELECT DISTINCT c.*
  FROM Crop c
  INNER JOIN FarmCrop uc 
    ON c.cropId = uc.cropId
  INNER JOIN Farm f
    ON f.farmId = uc.farmId
  WHERE f.userId = :userId
  ''')
  Future<List<CropEntity>> getPlantedCropByUserId(int userId);

  @Query('''
  SELECT DISTINCT c.*
  FROM Crop c
  INNER JOIN FarmCrop fc 
    ON c.cropId = fc.cropId
  WHERE fc.farmId = :farmId
  ''')
  Future<List<CropEntity>> getPlantedCropByFarmId(int farmId);

}
