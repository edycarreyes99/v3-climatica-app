import 'package:floor/floor.dart';

@Entity(
  tableName: 'DiseaseLivestockPrevention',
  primaryKeys: ['diseaseLivestockPreventionId', 'diseaseLivestockId'],
)
class DiseaseLivestockPreventionEntity {
  final int diseaseLivestockPreventionId;

  final int diseaseLivestockId;
  final String description;
  final int position;

  DiseaseLivestockPreventionEntity({
    required this.diseaseLivestockPreventionId,
    required this.diseaseLivestockId,
    required this.description,
    required this.position,
  });
}
