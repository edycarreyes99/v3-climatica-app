import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_livestock_control_entity.dart';

@dao
abstract class ParasiteLivestockControlDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<ParasiteLivestockControlEntity> list);

  @Query('SELECT * FROM ParasiteLivestockControl')
  Future<List<ParasiteLivestockControlEntity>> getAll();

  @Query('DELETE FROM ParasiteLivestockControl')
  Future<void> clear();

  @transaction
  Future<void> syncParasiteLivestockControl(List<ParasiteLivestockControlEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM ParasiteLivestockControl WHERE parasiteLivestockId = :parasiteLivestockId')
  Future<List<ParasiteLivestockControlEntity>> getAllByParasiteLivestockId(int parasiteLivestockId);
}
