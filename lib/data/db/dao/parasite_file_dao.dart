import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_file_entity.dart';

@dao
abstract class ParasiteFileDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<ParasiteFileEntity> list);

  @Query('SELECT * FROM ParasiteFile')
  Future<List<ParasiteFileEntity>> getAll();

  @Query('DELETE FROM ParasiteFile')
  Future<void> clear();

  @transaction
  Future<void> syncParasiteFile(List<ParasiteFileEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM ParasiteFile WHERE parasiteId = :parasiteLivestockId')
  Future<List<ParasiteFileEntity>> getAllByParasiteLivestockId(int parasiteLivestockId);
}
