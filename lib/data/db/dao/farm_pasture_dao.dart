import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/farm_pasture_entity.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_entity.dart';

@dao
abstract class FarmPastureDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<FarmPastureEntity> farmPastures);

  @Query('SELECT * FROM FarmPasture')
  Future<List<FarmPastureEntity>> getAll();

  @Query('DELETE FROM FarmPasture')
  Future<void> clear();

  @transaction
  Future<void> syncFarmPasture(List<FarmPastureEntity> farmPastures) async {
    await clear();
    await insertAll(farmPastures);
  }

  @Query('''
  SELECT DISTINCT p.*
  FROM Pasture p
  INNER JOIN FarmPasture fp ON p.pastureId = fp.pastureId
  WHERE fp.farmId = :farmId
  ''')
  Future<List<PastureEntity>> getFarmPastureByFarmId(int farmId);
}
