import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/stage_entity.dart';

@dao
abstract class StageDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<StageEntity> list);

  @Query('DELETE FROM Stage')
  Future<void> clear();

  @transaction
  Future<void> syncStage(List<StageEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM Stage')
  Future<List<StageEntity>> getAll();
}
