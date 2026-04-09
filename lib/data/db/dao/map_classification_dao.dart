import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/map_classification_entity.dart';

@dao
abstract class MapClassificationDao {
  @Query('SELECT * FROM MapClassificationEntity')
  Future<List<MapClassificationEntity>> getAll();

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<MapClassificationEntity> list);

  @Query('DELETE FROM MapClassificationEntity')
  Future<void> clear();

  @transaction
  Future<void> syncMapClassifications(List<MapClassificationEntity> list) async {
    await clear();
    await insertAll(list);
  }
}
