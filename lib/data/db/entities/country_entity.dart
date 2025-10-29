import 'package:floor/floor.dart';

/// Represents a country entity stored locally in the database.
/// This entity mirrors the structure received from the backend.
@Entity(tableName: 'Country')
class CountryEntity {
  /// Unique identifier for the country.
  @primaryKey
  final int countryID;

  /// Full name of the country (e.g., "Nicaragua").
  final String name;

  /// Numeric entry code for the country (e.g., 505).
  final int entryNumber;

  /// ISO Alpha-2 code for the country (e.g., "NI").
  final String isoAlpha2Code;

  CountryEntity({
    required this.countryID,
    required this.name,
    required this.entryNumber,
    required this.isoAlpha2Code,
  });
}
