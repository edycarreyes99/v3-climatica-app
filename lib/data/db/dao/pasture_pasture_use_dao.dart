import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_pasture_use_entity.dart';

@dao
abstract class PasturePastureUseDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<PasturePastureUseEntity> list);

  @Query('SELECT * FROM PasturePastureUse')
  Future<List<PasturePastureUseEntity>> getAll();

  @Query('DELETE FROM PasturePastureUse')
  Future<void> clear();

  @transaction
  Future<void> syncPasturePastureUse(List<PasturePastureUseEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM PasturePastureUse WHERE pastureId = :pastureId')
  Future<List<PasturePastureUseEntity>> getByPastureId(int pastureId);
}
