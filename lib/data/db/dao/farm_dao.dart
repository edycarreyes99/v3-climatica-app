import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/farm_crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_livestock_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_pasture_entity.dart';

@dao
abstract class FarmDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<FarmEntity> list);

  @Query('DELETE FROM Farm')
  Future<void> clear();

  @Query('DELETE FROM FarmCrop')
  Future<void> clearFarmCrops();

  @Query('DELETE FROM FarmLivestock')
  Future<void> clearFarmLivestock();

  @Query('DELETE FROM FarmPasture')
  Future<void> clearFarmPastures();

  @transaction
  Future<void> syncFarm(List<FarmEntity> farms) async {
    await clearFarmCrops();
    await clearFarmLivestock();
    await clearFarmPastures();
    await clear();
    await insertAll(farms);
  }

  @Query('''
    SELECT 
      f.farmId,
      f.latitude,
      f.longitude,
      f.name,
      f.plantingArea,
      f.measurementUnitId,
      f.landTenureId,
      f.departmentId,
      f.userId,
      f.uuid,
      d.name AS departmentName
    FROM Farm f
    LEFT JOIN Department d
      ON f.departmentId = d.departmentId
    WHERE f.userId = :userId
    ''')
  Future<List<FarmEntity>> getAllByUserId(int userId);

  @Query('''
    SELECT 
      f.farmId,
      f.latitude,
      f.longitude,
      f.name,
      f.plantingArea,
      f.measurementUnitId,
      f.landTenureId,
      f.departmentId,
      f.userId,
      f.uuid,
      d.name AS departmentName
    FROM Farm f
    LEFT JOIN Department d
      ON f.departmentId = d.departmentId
    WHERE f.farmId = :farmId
    ''')
  Future<FarmEntity?> getById(int farmId);

  @Query('DELETE FROM Farm WHERE farmId = :farmId')
  Future<void> deleteFarmById(int farmId);

  // --- FARM ---
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> upsertFarm(FarmEntity farm);

  // --- CROPS ---
  @Query('DELETE FROM FarmCrop WHERE farmId = :farmId')
  Future<void> deleteFarmCrops(int farmId);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertFarmCrops(List<FarmCropEntity> list);

  // --- LIVESTOCK ---
  @Query('DELETE FROM FarmLivestock WHERE farmId = :farmId')
  Future<void> deleteFarmLivestock(int farmId);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertFarmLivestock(List<FarmLivestockEntity> list);

  // --- PASTURES ---
  @Query('DELETE FROM FarmPasture WHERE farmId = :farmId')
  Future<void> deleteFarmPastures(int farmId);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertFarmPastures(List<FarmPastureEntity> list);

  @transaction
  Future<void> upsertFarmTransation(
    FarmEntity farm,
    List<FarmCropEntity> crops,
    List<FarmLivestockEntity> livestock,
    List<FarmPastureEntity> pastures,
  ) async {
    await upsertFarm(farm);

    // Sync crops
    await deleteFarmCrops(farm.farmId);
    if (crops.isNotEmpty) {
      await insertFarmCrops(crops);
    }

    // Sync livestock
    await deleteFarmLivestock(farm.farmId);
    if (livestock.isNotEmpty) {
      await insertFarmLivestock(livestock);
    }

    // Sync pastures
    await deleteFarmPastures(farm.farmId);
    if (pastures.isNotEmpty) {
      await insertFarmPastures(pastures);
    }
  }

  @transaction
  Future<void> deleteFarm(int farmId) async {
    await deleteFarmCrops(farmId);
    await deleteFarmLivestock(farmId);
    await deleteFarmPastures(farmId);
    await deleteFarmById(farmId);
  }
}
