import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_use_entity.dart';

@dao
abstract class PastureUseDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<PastureUseEntity> list);

  @Query('SELECT * FROM PastureUse')
  Future<List<PastureUseEntity>> getAll();

  @Query('DELETE FROM PastureUse')
  Future<void> clear();

  @transaction
  Future<void> syncPastureUse(List<PastureUseEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM PastureUse WHERE pastureUseId IN (:pastureUsesIds)')
  Future<List<PastureUseEntity>> getByIds(List<int> pastureUsesIds);
}
