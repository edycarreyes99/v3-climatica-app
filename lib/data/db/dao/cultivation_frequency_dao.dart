import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/cultivation_frequency_entity.dart';

@dao
abstract class CultivationFrequencyDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<CultivationFrequencyEntity> list);

  @Query('DELETE FROM CultivationFrequency')
  Future<void> clear();

  @transaction
  Future<void> syncCultivationFrequency(
    List<CultivationFrequencyEntity> list,
  ) async {
    await clear();
    await insertAll(list);
  }

  @Query(
    'SELECT * FROM CultivationFrequency ORDER BY cultivationFrequencyId ASC',
  )
  Future<List<CultivationFrequencyEntity>> getAll();

  @Query(
    'SELECT * FROM CultivationFrequency WHERE cultivationFrequencyId = :id',
  )
  Future<CultivationFrequencyEntity?> getById(int id);
}
