import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/pest_file_entity.dart';

@dao
abstract class PestFileDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<PestFileEntity> list);

  @Query('SELECT * FROM PestFile')
  Future<List<PestFileEntity>> getAll();

  @Query('DELETE FROM PestFile')
  Future<void> clear();

  @transaction
  Future<void> syncPestFile(List<PestFileEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM PestFile WHERE pestId = :pestId')
  Future<List<PestFileEntity>> getAllByPestId(int pestId);
}
