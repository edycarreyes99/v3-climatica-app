import 'package:floor/floor.dart';

@Entity(tableName: 'MeasurementUnit')
class MeasurementUnitEntity {
  @PrimaryKey(autoGenerate: true)
  final int measurementUnitId;

  final String name;
  final String description;
  final String abbreviation;
  final bool? area;
  final bool? weight;
  final bool? weather;

  MeasurementUnitEntity({
    required this.measurementUnitId,
    required this.name,
    required this.description,
    required this.abbreviation,
    this.area,
    this.weight,
    this.weather,
  });
}
