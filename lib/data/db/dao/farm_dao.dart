import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/farm_crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_livestock_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_pasture_entity.dart';
import 'package:v3_climatica_app/data/db/queries/farm_livestock_productivity_query.dart';
import 'package:v3_climatica_app/data/db/queries/farm_pasture_performance_query.dart';
import 'package:v3_climatica_app/data/db/queries/farm_selector_query.dart';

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

  @Query('''
  SELECT DISTINCT 
    L.livestockId   as livestockId,
    L.name          as name,
    L.thumbnail     as thumbnail,
    G.name          as genderName,
    G.genderId      as genderId,
    P.purposeId     as purposeId,
    P.name          as purposeName,
    LP.min          as min,
    LP.max          as max,
    MU.abbreviation as measurementUnitAbbreviation
  FROM Farm F
    INNER JOIN FarmLivestock FL ON F.farmId = FL.farmId
    INNER JOIN Livestock L ON FL.livestockId = L.livestockId
    INNER JOIN LivestockProductivity LP ON L.livestockId = LP.livestockId
    INNER JOIN MeasurementUnit MU ON LP.measurementUnitId = MU.measurementUnitId
    INNER JOIN Purpose P ON LP.purposeId = P.purposeId
    INNER JOIN Gender G ON LP.genderId = G.genderId
  ''')
  Future<List<FarmLivestockProductivityQuery>> getLivestockProductivity();

  @Query('''
  SELECT DISTINCT 
    P.pastureId as pastureId,
    P.name      as name,
    P.thumbnail as thumbnail,
    P.minYield  as minYield,
    P.maxYield  as maxYield
  FROM Farm F
    INNER JOIN FarmPasture FP ON F.farmId = FP.farmId
    INNER JOIN Pasture P ON FP.pastureId = P.pastureId
  ''')
  Future<List<FarmPasturePerformanceQuery>> getFarmPasturePerformance();

  @Query('''
 SELECT f.farmId,
    f.name,
    f.latitude,
    f.longitude,
    f.plantingArea,
    d.name AS departmentName,
    mu.name AS measurementUnitName,
    GROUP_CONCAT(c.name, ', ') AS cropsNames
  FROM Farm f
  LEFT JOIN Department d ON f.departmentId = d.departmentId
  LEFT JOIN MeasurementUnit mu ON f.measurementUnitId = mu.measurementUnitId
  LEFT JOIN FarmCrop fc ON fc.farmId = f.farmId
  LEFT JOIN Crop c ON c.cropId = fc.cropId
  WHERE f.userId = :userId
  GROUP BY f.farmId,
           f.name,
           f.latitude,
           f.longitude,
           f.plantingArea,
           d.name,
           mu.name
''')
  Future<List<FarmEntityQuery>> getSelectorFarms(int userId);
}
