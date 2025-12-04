import 'package:floor/floor.dart';

@Entity(tableName: 'MeasurementUnit')
class MeasurementUnitEntity {
  @PrimaryKey(autoGenerate: true)
  final int? measurementUnitId;

  final String name;
  final String description;
  final String abbreviation;
  final double? area;
  final double? weight;
  final double? weather;

  MeasurementUnitEntity({
    this.measurementUnitId,
    required this.name,
    required this.description,
    required this.abbreviation,
    this.area,
    this.weight,
    this.weather,
  });
}
