import 'package:floor/floor.dart';

@Entity(tableName: 'LocationSelectorQuery')
class LocationEntityQuery {
  @primaryKey
  final int locationId;
  final String name;
  final double latitude;
  final double longitude;
  final double plantingArea;
  final String? departmentName;
  final String? measurementUnitName;

  LocationEntityQuery({
    required this.locationId,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.plantingArea,
    this.departmentName,
    this.measurementUnitName,
  });
}
