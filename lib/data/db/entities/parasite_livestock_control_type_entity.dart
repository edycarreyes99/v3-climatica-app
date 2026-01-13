import 'package:floor/floor.dart';

@Entity(tableName: 'ParasiteLivestockControlType')
class ParasiteLivestockControlTypeEntity {
  @primaryKey
  final int parasiteLivestockControlTypeId;

  final String name;
  final bool status;

  ParasiteLivestockControlTypeEntity({
    required this.parasiteLivestockControlTypeId,
    required this.name,
    required this.status,
  });
}
