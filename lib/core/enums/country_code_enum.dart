// lib/core/enums/country_code.dart

/// Represents supported country codes in the app.
/// Use ISO 3166-1 alpha-2 format (two-letter country codes).
enum CountryCodeEnum {
  GT('GT'); // Guatemala

  /// Constructor
  const CountryCodeEnum(this.value);

  /// get value from enum
  final String value;
}
