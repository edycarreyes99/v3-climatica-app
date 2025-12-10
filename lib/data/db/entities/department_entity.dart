
import 'package:floor/floor.dart';

@Entity(tableName: 'Department')
class DepartmentEntity {
  @PrimaryKey(autoGenerate: true)
  final int departmentId;

  final int countryId;

  final String name;
  final String code;
  final double latitude;
  final double longitude;

  DepartmentEntity({
    required this.departmentId,
    required this.countryId,
    required this.name,
    required this.code,
    required this.latitude,
    required this.longitude,
  });
}