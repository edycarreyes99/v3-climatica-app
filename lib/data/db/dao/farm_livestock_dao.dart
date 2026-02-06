import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/farm_livestock_entity.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_entity.dart';

@dao
abstract class FarmLivestockDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<FarmLivestockEntity> farmLivestocks);

  @Query('SELECT * FROM FarmLivestock')
  Future<List<FarmLivestockEntity>> getAll();

  @Query('DELETE FROM FarmLivestock')
  Future<void> clear();

  @transaction
  Future<void> syncFarmLivestock(
    List<FarmLivestockEntity> farmLivestocks,
  ) async {
    await clear();
    await insertAll(farmLivestocks);
  }

  @Query('''
  SELECT DISTINCT l.*
  FROM Livestock l
  INNER JOIN FarmLivestock fl ON l.livestockId = fl.livestockId
  WHERE fl.farmId = :farmId
  ''')
  Future<List<LivestockEntity>> getFarmLivestockByFarmId(int farmId);
}
