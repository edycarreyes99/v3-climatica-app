
import 'package:floor/floor.dart';

@Entity(tableName: 'CountryDepartment')
class CountryDepartmentEntity {
  @PrimaryKey(autoGenerate: true)
  final int? countryDepartmentId;

  final int countryId;

  final int countryEntryNumber;

  final String name;
  final String code;
  final double latitude;
  final double longitude;

  CountryDepartmentEntity({
    this.countryDepartmentId,
    required this.countryId,
    required this.countryEntryNumber,
    required this.name,
    required this.code,
    required this.latitude,
    required this.longitude,
  });
}