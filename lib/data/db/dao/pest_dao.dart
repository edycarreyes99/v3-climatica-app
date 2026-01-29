import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/pest_entity.dart';

@dao
abstract class PestDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<PestEntity> list);

  @Query('SELECT * FROM Pest')
  Future<List<PestEntity>> getAll();

  @Query('DELETE FROM Pest')
  Future<void> clear();

  @transaction
  Future<void> syncPest(List<PestEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM Pest WHERE pestId = :pestId')
  Future<PestEntity?> getById(int pestId);
}
