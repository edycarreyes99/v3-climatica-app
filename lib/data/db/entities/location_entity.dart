import 'package:floor/floor.dart';

@Entity(tableName: 'Location')
class LocationEntity {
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

  LocationEntity({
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
  });
}
