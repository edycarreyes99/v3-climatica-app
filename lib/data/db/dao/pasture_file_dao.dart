import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_file_entity.dart';

@dao
abstract class PastureFileDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<PastureFileEntity> list);

  @Query('SELECT * FROM PastureFile')
  Future<List<PastureFileEntity>> getAll();

  @Query('SELECT * FROM PastureFile WHERE pastureId = :pastureId')
  Future<List<PastureFileEntity>> getByPastureId(int pastureId);

  @Query('DELETE FROM PastureFile')
  Future<void> clear();

  @transaction
  Future<void> syncPastureFile(List<PastureFileEntity> list) async {
    await clear();
    await insertAll(list);
  }
}
