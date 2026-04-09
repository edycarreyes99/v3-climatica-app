import 'package:floor/floor.dart';

@Entity(tableName: 'FarmSelectorQuery')
class FarmEntityQuery {
  @primaryKey
  final int farmId;
  final String name;
  final double latitude;
  final double longitude;
  final double plantingArea;
  final int measurementUnitId;
  final int? departmentId;
  final int userId;
  final String uuid;
  final String? departmentName;
  final String? measurementUnitName;
  final String? cropsNames;

  FarmEntityQuery({
    required this.farmId,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.plantingArea,
    required this.measurementUnitId,
    this.departmentId,
    required this.userId,
    required this.uuid,
    this.departmentName,
    this.measurementUnitName,
    this.cropsNames,
  });
}
