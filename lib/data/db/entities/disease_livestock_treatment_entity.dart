import 'package:floor/floor.dart';

@Entity(
  tableName: 'DiseaseLivestockTreatment',
  primaryKeys: ['diseaseLivestockTreatmentId', 'diseaseLivestockId'],
)
class DiseaseLivestockTreatmentEntity {
  final int diseaseLivestockTreatmentId;

  final int diseaseLivestockId;
  final String description;
  final int position;

  DiseaseLivestockTreatmentEntity({
    required this.diseaseLivestockTreatmentId,
    required this.diseaseLivestockId,
    required this.description,
    required this.position,
  });
}
