import 'package:floor/floor.dart';

@Entity(
  tableName: 'LivestockProductivity',
  primaryKeys: ['livestockId', 'purposeId', 'measurementUnitId', 'genderId'],
)
class LivestockProductivityEntity {
  final int livestockId;
  final int purposeId;
  final int measurementUnitId;
  final int genderId;
  final double min;
  final double max;

  LivestockProductivityEntity({
    required this.livestockId,
    required this.purposeId,
    required this.measurementUnitId,
    required this.genderId,
    required this.min,
    required this.max,
  });
}
