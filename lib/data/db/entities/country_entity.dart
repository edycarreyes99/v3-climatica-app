import 'package:floor/floor.dart';

/// Represents a country entity stored locally in the database.
/// This entity mirrors the structure received from the backend.
@Entity(tableName: 'Country')
class CountryEntity {
  /// Unique identifier for the country.
  @primaryKey
  final int countryId;

  /// Full name of the country (e.g., "Nicaragua").
  final String name;

  /// Numeric entry code for the country (e.g., 505).
  final int entryNumber;

  /// ISO Alpha-2 code for the country (e.g., "NI").
  final String isoAlpha2Code;

  /// Number of digits in phone numbers for the country.
  final int phoneDigits;

  /// Status of row.
  final bool status;

  CountryEntity({
    required this.countryId,
    required this.name,
    required this.entryNumber,
    required this.isoAlpha2Code,
    required this.phoneDigits,
    required this.status,
  });
}
