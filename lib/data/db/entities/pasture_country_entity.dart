import 'package:floor/floor.dart';

@Entity(tableName: 'PastureCountry', primaryKeys: ['pastureId', 'countryId'])
class PastureCountryEntity {
  final int pastureId;
  final int countryId;
  final String name;

  PastureCountryEntity({
    required this.pastureId,
    required this.countryId,
    required this.name,
  });
}
