import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_manage_type_entity.dart';

@dao
abstract class PastureManageTypeDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<PastureManageTypeEntity> list);

  @Query('SELECT * FROM PastureManageType')
  Future<List<PastureManageTypeEntity>> getAll();

  @Query('DELETE FROM PastureManageType')
  Future<void> clear();

  @transaction
  Future<void> syncPastureManageType(List<PastureManageTypeEntity> list) async {
    await clear();
    await insertAll(list);
  }
}
