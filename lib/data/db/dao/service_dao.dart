import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/service_entity.dart';

/// Data Access Object (DAO) for managing ServiceEntity operations.
/// Provides methods for reading, writing, and clearing local Service data.
@dao
abstract class ServiceDao {

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<ServiceEntity> list);

  /// Clears all stored Service data.
  @Query('DELETE FROM Service')
  Future<void> clear();

  @transaction
  Future<void> syncService(List<ServiceEntity> categories) async {
    await clear();
    await insertAll(categories);
  }

  @Query('SELECT * FROM Service ORDER BY name ASC')
  Future<List<ServiceEntity>> getAll();

}
