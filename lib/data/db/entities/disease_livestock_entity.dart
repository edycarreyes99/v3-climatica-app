import 'package:floor/floor.dart';

@Entity(
  tableName: 'DiseaseLivestock',
  primaryKeys: ['diseaseLivestockId', 'diseaseLivestockClassificationId'],
)
class DiseaseLivestockEntity {
  final int diseaseLivestockId;

  final int diseaseLivestockClassificationId;
  final String name;
  final String causalAgent;
  final bool status;
  final String? thumbnail;

  DiseaseLivestockEntity({
    required this.diseaseLivestockId,
    required this.diseaseLivestockClassificationId,
    required this.name,
    required this.causalAgent,
    required this.status,
    this.thumbnail,
  });
}
