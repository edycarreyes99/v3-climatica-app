import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/farm_highlight_entity.dart';

@dao
abstract class FarmHighlightDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<FarmHighlightEntity> list);

  @Query('DELETE FROM FarmHighlight')
  Future<void> clear();

  @transaction
  Future<void> syncFarmHighlight(List<FarmHighlightEntity> farmHighlightEntity,
  ) async {
    await clear();
    await insertAll(farmHighlightEntity);
  }

  @Query('SELECT * FROM FarmHighlight')
  Future<List<FarmHighlightEntity>> getAll();
}
