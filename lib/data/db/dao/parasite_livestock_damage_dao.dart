import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_livestock_damage_entity.dart';

@dao
abstract class ParasiteLivestockDamageDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<ParasiteLivestockDamageEntity> list);

  @Query('SELECT * FROM ParasiteLivestockDamage')
  Future<List<ParasiteLivestockDamageEntity>> getAll();

  @Query('DELETE FROM ParasiteLivestockDamage')
  Future<void> clear();

  @transaction
  Future<void> syncParasiteLivestockDamage(List<ParasiteLivestockDamageEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM ParasiteLivestockDamage WHERE parasiteLivestockId = :parasiteLivestockId')
  Future<List<ParasiteLivestockDamageEntity>> getAllByParasiteLivestockId(int parasiteLivestockId);
}
