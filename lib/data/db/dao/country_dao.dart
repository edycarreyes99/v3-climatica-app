import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/country_entity.dart';

/// Data Access Object (DAO) for managing CountryEntity operations.
/// Provides methods for reading, writing, and clearing local country data.
@dao
abstract class CountryDao {
  /// Returns all countries stored in the local database.
  @Query('SELECT * FROM CountryEntity')
  Future<List<CountryEntity>> getAllCountries();

  /// Returns a single country by its ID.
  @Query('SELECT * FROM CountryEntity WHERE countryID = :id')
  Future<CountryEntity?> findCountryById(int id);

  /// Inserts a single country into the database.
  @insert
  Future<void> insertCountry(CountryEntity country);

  /// Inserts multiple countries into the database.
  @insert
  Future<void> insertCountries(List<CountryEntity> countries);

  /// Updates a country's information.
  @update
  Future<void> updateCountry(CountryEntity country);

  /// Deletes a specific country from the database.
  @delete
  Future<void> deleteCountry(CountryEntity country);

  /// Clears all stored country data.
  @Query('DELETE FROM CountryEntity')
  Future<void> clearCountries();
}
