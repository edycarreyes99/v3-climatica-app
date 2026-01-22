import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_productivity_entity.dart';

@dao
abstract class LivestockProductivityDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<LivestockProductivityEntity> items);

  @Query('SELECT * FROM LivestockProductivity')
  Future<List<LivestockProductivityEntity>> getAll();

  @Query('SELECT * FROM LivestockProductivity WHERE livestockId = :livestockId')
  Future<List<LivestockProductivityEntity>> getAllByLivestockId(int livestockId);

  @Query('DELETE FROM LivestockProductivity')
  Future<void> clear();

  @transaction
  Future<void> syncLivestockProductivity(List<LivestockProductivityEntity> items) async {
    await clear();
    await insertAll(items);
  }
}
