import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_file_entity.dart';

@dao
abstract class LivestockFileDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<LivestockFileEntity> list);

  @Query('SELECT * FROM LivestockFile')
  Future<List<LivestockFileEntity>> getAll();

  @Query('SELECT * FROM LivestockFile WHERE livestockId = :livestockId')
  Future<List<LivestockFileEntity>> getAllByLivestockId(int livestockId);

  @Query('DELETE FROM LivestockFile')
  Future<void> clear();

  @transaction
  Future<void> syncLivestockFile(List<LivestockFileEntity> list) async {
    await clear();
    await insertAll(list);
  }
}
