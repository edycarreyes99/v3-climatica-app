import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/farm_livestock_entity.dart';

@dao
abstract class FarmLivestockDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<FarmLivestockEntity> farmLivestocks);

  @Query('SELECT * FROM FarmLivestock')
  Future<List<FarmLivestockEntity>> getAll();

  @Query('DELETE FROM FarmLivestock')
  Future<void> clear();

  @transaction
  Future<void> syncFarmLivestock(List<FarmLivestockEntity> farmLivestocks) async {
    await clear();
    await insertAll(farmLivestocks);
  }
}
