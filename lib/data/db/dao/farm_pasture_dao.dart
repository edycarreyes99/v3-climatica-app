import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/farm_pasture_entity.dart';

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
}
