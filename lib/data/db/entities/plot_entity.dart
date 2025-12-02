import 'package:floor/floor.dart';

@Entity(tableName: 'Plot')
class PlotEntity {
  @primaryKey
  final int? plotId;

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

  PlotEntity({
    this.plotId,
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
