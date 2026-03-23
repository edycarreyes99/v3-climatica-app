import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/resilience_level_entity.dart';

@dao
abstract class ResilienceLevelDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<ResilienceLevelEntity> list);

  @Query('DELETE FROM ResilienceLevel')
  Future<void> clear();

  @transaction
  Future<void> syncResilienceLevel(List<ResilienceLevelEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM ResilienceLevel WHERE resilienceLevelId = :id')
  Future<ResilienceLevelEntity?> getById(int id);

  @Query('SELECT * FROM ResilienceLevel ORDER BY scoreMin ASC')
  Future<List<ResilienceLevelEntity>> getAll();
}
