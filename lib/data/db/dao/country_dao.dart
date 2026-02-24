import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/country_entity.dart';

/// Data Access Object (DAO) for managing CountryEntity operations.
/// Provides methods for reading, writing, and clearing local country data.
@dao
abstract class CountryDao {

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<CountryEntity> list);

  /// Clears all stored country data.
  @Query('DELETE FROM Country')
  Future<void> clear();

  @transaction
  Future<void> syncCountry(List<CountryEntity> categories) async {
    await clear();
    await insertAll(categories);
  }

  @Query('SELECT * FROM Country ORDER BY name ASC')
  Future<List<CountryEntity>> getAll();

  @Query('SELECT * FROM Country WHERE countryId = :id')
  Future<CountryEntity?> getById(int id);

}
