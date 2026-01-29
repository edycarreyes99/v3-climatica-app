import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_livestock_entity.dart';

@dao
abstract class ParasiteLivestockDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<ParasiteLivestockEntity> list);

  @Query('SELECT * FROM ParasiteLivestock')
  Future<List<ParasiteLivestockEntity>> getAll();

  @Query('DELETE FROM ParasiteLivestock')
  Future<void> clear();

  @transaction
  Future<void> syncParasiteLivestock(List<ParasiteLivestockEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM ParasiteLivestock WHERE parasiteLivestockId = :parasiteLivestockId')
  Future<ParasiteLivestockEntity?> getById(int parasiteLivestockId);
}
