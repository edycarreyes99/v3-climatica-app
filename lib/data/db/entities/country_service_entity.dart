import 'package:floor/floor.dart';

/// Represents Country service stored locally.
@Entity(tableName: 'CountryService')
class CountryServiceEntity {

  @primaryKey
  final int serviceId;

  /// Service name
  final String name;

  /// image URL
  final String nameKey;

  CountryServiceEntity({
    required this.serviceId,
    required this.name,
    required this.nameKey
  });
}
