import 'package:floor/floor.dart';

@Entity(tableName: 'ParasiteLivestockClassification')
class ParasiteLivestockClassificationEntity {
  @primaryKey
  final int parasiteLivestockClassificationId;

  final String name;
  final bool status;

  ParasiteLivestockClassificationEntity({
    required this.parasiteLivestockClassificationId,
    required this.name,
    required this.status,
  });
}
