class CountryModel {
  final int countryId;
  final String name;
  final String isoAlpha2Code;
  final int entryNumber;
  final int phoneDigits;

  CountryModel({
    required this.countryId,
    required this.name,
    required this.isoAlpha2Code,
    required this.entryNumber,
    required this.phoneDigits,
  });
}