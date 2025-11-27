import 'package:floor/floor.dart';

@Entity(tableName: 'Plot')
class PlotEntity {
  @primaryKey
  final int? plotId;

  final double lat;
  final double long;
  final String name;
  final double plantingArea;
  final int unitOfMeasurement;
  final int tenure;

  PlotEntity({
    this.plotId,
    required this.lat,
    required this.long,
    required this.name,
    required this.plantingArea,
    required this.unitOfMeasurement,
    required this.tenure,
  });
}
