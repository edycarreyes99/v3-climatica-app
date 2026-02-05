  import 'package:floor/floor.dart';
  import 'package:v3_climatica_app/data/db/entities/farm_entity.dart';

  @dao
  abstract class FarmDao {
    @Insert(onConflict: OnConflictStrategy.replace)
    Future<void> insertAll(List<FarmEntity> list);

    @Insert(onConflict: OnConflictStrategy.replace)
    Future<int> insert(FarmEntity farm);

    @Query('DELETE FROM Farm')
    Future<void> clear();

    @transaction
    Future<void> syncFarm(List<FarmEntity> farms) async {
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
  }
