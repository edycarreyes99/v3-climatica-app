import 'package:floor/floor.dart';

@Entity(tableName: 'DiseaseLivestockClassification')
class DiseaseLivestockClassificationEntity {
  @primaryKey
  final int diseaseLivestockClassificationId;

  final String name;
  final bool status;

  DiseaseLivestockClassificationEntity({
    required this.diseaseLivestockClassificationId,
    required this.name,
    required this.status,
  });
}
