import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_livestock_control_type_entity.dart';

@dao
abstract class ParasiteLivestockControlTypeDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<ParasiteLivestockControlTypeEntity> list);

  @Query('SELECT * FROM ParasiteLivestockControlType')
  Future<List<ParasiteLivestockControlTypeEntity>> getAll();

  @Query('DELETE FROM ParasiteLivestockControlType')
  Future<void> clear();

  @transaction
  Future<void> syncParasiteLivestockControlType(
    List<ParasiteLivestockControlTypeEntity> list,
  ) async {
    await clear();
    await insertAll(list);
  }
}
