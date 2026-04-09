import 'package:floor/floor.dart';

@Entity(tableName: 'LocationSelectorQuery')
class LocationEntityQuery {
  @primaryKey
  final int locationId;
  final String name;
  final double latitude;
  final double longitude;
  final double plantingArea;
  final int measurementUnitId;
  final int departmentId;
  final int countryId;
  final int userId;
  final String uuid;
  final bool status;
  final String? departmentName;
  final String? measurementUnitName;

  LocationEntityQuery({
    required this.locationId,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.plantingArea,
    required this.measurementUnitId,
    required this.departmentId,
    required this.countryId,
    required this.userId,
    required this.uuid,
    required this.status,
    this.departmentName,
    this.measurementUnitName,
  });
}
