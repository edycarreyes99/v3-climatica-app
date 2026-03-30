import 'package:floor/floor.dart';

@Entity(tableName: 'IrrigationWaterSource')
class IrrigationWaterSourceEntity {
  @primaryKey
  final int irrigationWaterSourceId;
  final String name;
  final String description;
  final bool status;

  IrrigationWaterSourceEntity({
    required this.irrigationWaterSourceId,
    required this.name,
    required this.description,
    required this.status,
  });
}
