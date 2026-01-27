import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/management_type_entity.dart';

@dao
abstract class ManagementTypeDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<ManagementTypeEntity> items);

  @Query('SELECT * FROM ManagementType')
  Future<List<ManagementTypeEntity>> getAll();

  @Query('DELETE FROM ManagementType')
  Future<void> clear();

  @transaction
  Future<void> syncManagementType(List<ManagementTypeEntity> items) async {
    await clear();
    await insertAll(items);
  }
}
