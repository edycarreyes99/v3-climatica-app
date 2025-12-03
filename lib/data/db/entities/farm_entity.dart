import 'package:floor/floor.dart';

@Entity(tableName: 'Farm')
class FarmEntity {
  @primaryKey
  final int? farmId;

  final double latitude;
  final double longitude;
  final String name;
  final double plantingArea;
  final int unitOfMeasurement;
  final int tenure;
  final int? departmentId;
  final int countryId;
  final int userId;
  final String uuid;

  FarmEntity({
    this.farmId,
    required this.latitude,
    required this.longitude,
    required this.name,
    required this.plantingArea,
    required this.unitOfMeasurement,
    required this.tenure,
    required this.countryId,
    required this.userId,
    required this.uuid,
    this.departmentId,
  });
}
