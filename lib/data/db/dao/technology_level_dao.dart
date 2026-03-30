import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/technology_level_entity.dart';

@dao
abstract class TechnologyLevelDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<TechnologyLevelEntity> items);

  @Query('SELECT * FROM TechnologyLevel')
  Future<List<TechnologyLevelEntity>> getAll();

  @Query('SELECT * FROM TechnologyLevel WHERE technologyLevelId = :id')
  Future<TechnologyLevelEntity?> getById(int id);

  @Query('DELETE FROM TechnologyLevel')
  Future<void> clear();

  @transaction
  Future<void> syncTechnologyLevel(List<TechnologyLevelEntity> items) async {
    await clear();
    await insertAll(items);
  }
}
