import 'package:floor/floor.dart';

@Entity(tableName: 'ResilienceLevel')
class ResilienceLevelEntity {
  @primaryKey
  final int resilienceLevelId;
  final String name;
  final String message;
  final String criteria;
  final int scoreMin;
  final int scoreMax;
  final String imageUrl;

  ResilienceLevelEntity({
    required this.resilienceLevelId,
    required this.name,
    required this.message,
    required this.criteria,
    required this.scoreMin,
    required this.scoreMax,
    required this.imageUrl,
  });
}
