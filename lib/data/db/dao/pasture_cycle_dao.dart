import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_cycle_entity.dart';

@dao
abstract class PastureCycleDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<PastureCycleEntity> list);

  @Query('SELECT * FROM PastureCycle')
  Future<List<PastureCycleEntity>> getAll();

  @Query('DELETE FROM PastureCycle')
  Future<void> clear();

  @transaction
  Future<void> syncPastureCycle(List<PastureCycleEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM PastureCycle WHERE pastureCycleId = :pastureCycleId')
  Future<PastureCycleEntity?> getById(int pastureCycleId);
}
