import 'package:floor/floor.dart';

@Entity(
  tableName: 'DiseaseLivestockSymptom',
  primaryKeys: ['diseaseLivestockSymptomId', 'diseaseLivestockId'],
)
class DiseaseLivestockSymptomEntity {
  final int diseaseLivestockSymptomId;

  final int diseaseLivestockId;
  final String description;
  final int position;

  DiseaseLivestockSymptomEntity({
    required this.diseaseLivestockSymptomId,
    required this.diseaseLivestockId,
    required this.description,
    required this.position,
  });
}
