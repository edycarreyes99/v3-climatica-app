import 'package:floor/floor.dart';

@Entity(tableName: 'PastureNutrition', primaryKeys: ['pastureNutritionId', 'pastureId'])
class PastureNutritionEntity {
  final int pastureNutritionId;
  final int pastureId;
  final String description;
  final double min;
  final double max;
  final int position;

  PastureNutritionEntity({
    required this.pastureNutritionId,
    required this.pastureId,
    required this.description,
    required this.min,
    required this.max,
    required this.position,
  });
}
