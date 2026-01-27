import 'package:floor/floor.dart';

@Entity(tableName: 'CropPractice', primaryKeys: ['cropPracticeId', 'cropId', 'stageId'])
class CropPracticeEntity {
  final int cropPracticeId;
  final int cropId;
  final int stageId;
  final int position;
  final String description;

  CropPracticeEntity({
    required this.cropPracticeId,
    required this.cropId,
    required this.stageId,
    required this.position,
    required this.description,
  });
}
