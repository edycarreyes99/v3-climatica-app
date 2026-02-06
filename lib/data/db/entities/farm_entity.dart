import 'package:floor/floor.dart';

@Entity(
  tableName: 'Farm',
  indices: [
    Index(value: ['uuid'], unique: true),
  ],
)
class FarmEntity {

  @primaryKey
  final int farmId; // Remote server ID
  final double latitude;
  final double longitude;
  final String name;
  final double plantingArea;
  final int measurementUnitId;
  final int landTenureId;
  final int? departmentId;
  final String? departmentName; //from departament column
  final int userId;
  final String uuid;

  FarmEntity({
    required this.farmId,
    required this.latitude,
    required this.longitude,
    required this.name,
    required this.plantingArea,
    required this.measurementUnitId,
    required this.landTenureId,
    required this.userId,
    required this.uuid,
    required this.departmentId,
    required this.departmentName
  });
}
