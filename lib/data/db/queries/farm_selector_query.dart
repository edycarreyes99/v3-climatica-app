import 'package:floor/floor.dart';

@Entity(tableName: 'FarmSelectorQuery')
class FarmSelectorQuery {
  @primaryKey
  final int farmId;
  final String name;
  final double latitude;
  final double longitude;
  final double plantingArea;
  final String? departmentName;
  final String? measurementUnitName;
  final String? cropsNames;

  FarmSelectorQuery({
    required this.farmId,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.plantingArea,
    this.departmentName,
    this.measurementUnitName,
    this.cropsNames,
  });
}
