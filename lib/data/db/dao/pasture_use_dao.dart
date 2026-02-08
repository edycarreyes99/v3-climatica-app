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

  @Query('''
   SELECT p.*
   FROM PastureUse p
   INNER JOIN PasturePastureUse up 
     ON p.PastureUseId = up.PastureUseId
   INNER JOIN Pasture u
     ON up.pastureId = u.pastureId
   WHERE u.pastureId = :pastureId
   ''')
  Future<List<PastureUseEntity>> getPastureUseByPastureId(int pastureId);
}
