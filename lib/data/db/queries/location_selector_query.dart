import 'package:floor/floor.dart';

@Entity(tableName: 'LocationSelectorQuery')
class LocationSelectorQuery {
  @primaryKey
  final int locationId;
  final String name;
  final double latitude;
  final double longitude;
  final double plantingArea;
  final String? departmentName;
  final String? measurementUnitName;

  LocationSelectorQuery({
    required this.locationId,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.plantingArea,
    this.departmentName,
    this.measurementUnitName,
  });
}
