import 'package:floor/floor.dart';

@Entity(
  tableName: 'DiseaseLivestockTransmission',
  primaryKeys: ['diseaseLivestockTransmissionId', 'diseaseLivestockId'],
)
class DiseaseLivestockTransmissionEntity {
  final int diseaseLivestockTransmissionId;

  final int diseaseLivestockId;
  final String description;
  final int position;

  DiseaseLivestockTransmissionEntity({
    required this.diseaseLivestockTransmissionId,
    required this.diseaseLivestockId,
    required this.description,
    required this.position,
  });
}
