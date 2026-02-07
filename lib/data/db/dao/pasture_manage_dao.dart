import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_manage_entity.dart';

@dao
abstract class PastureManageDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<PastureManageEntity> list);

  @Query('SELECT * FROM PastureManage')
  Future<List<PastureManageEntity>> getAll();

  @Query('SELECT * FROM PastureManage WHERE pastureId = :pastureId')
  Future<List<PastureManageEntity>> getByPastureId(int pastureId);

  @Query('DELETE FROM PastureManage')
  Future<void> clear();

  @transaction
  Future<void> syncPastureManage(List<PastureManageEntity> list) async {
    await clear();
    await insertAll(list);
  }
}
