import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_management_entity.dart';

@dao
abstract class LivestockManagementDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<LivestockManagementEntity> items);

  @Query('SELECT * FROM LivestockManagement')
  Future<List<LivestockManagementEntity>> getAll();

  @Query('SELECT * FROM LivestockManagement WHERE livestockId = :livestockId')
  Future<List<LivestockManagementEntity>> getAllByLivestockId(int livestockId);

  @Query('DELETE FROM LivestockManagement')
  Future<void> clear();

  @transaction
  Future<void> syncLivestockManagement(List<LivestockManagementEntity> items) async {
    await clear();
    await insertAll(items);
  }
}
