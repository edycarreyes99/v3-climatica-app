import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/purpose_entity.dart';

@dao
abstract class PurposeDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<PurposeEntity> purposes);

  @Query('SELECT * FROM Purpose')
  Future<List<PurposeEntity>> getAll();

  @Query('DELETE FROM Purpose')
  Future<void> clear();

  @transaction
  Future<void> syncPurpose(List<PurposeEntity> purposeEntities) async {
    await clear();
    await insertAll(purposeEntities);
  }
}
