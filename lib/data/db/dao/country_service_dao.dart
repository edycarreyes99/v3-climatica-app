import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/country_service_entity.dart';

/// Data Access Object (DAO) for managing ServiceEntity operations.
/// Provides methods for reading, writing, and clearing local Service data.
@dao
abstract class CountryServiceDao {

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<CountryServiceEntity> list);

  /// Clears all stored Service data.
  @Query('DELETE FROM CountryService')
  Future<void> clear();

  @transaction
  Future<void> syncCountryService(List<CountryServiceEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM CountryService ORDER BY name ASC')
  Future<List<CountryServiceEntity>> getAll();

}
