import 'package:floor/floor.dart';

@Entity(
  tableName: 'ParasiteLivestockDamage',
  primaryKeys: ['parasiteLivestockDamageId', 'parasiteLivestockId'],
)
class ParasiteLivestockDamageEntity {
  final int parasiteLivestockDamageId;

  final int parasiteLivestockId;
  final String description;
  final int position;

  ParasiteLivestockDamageEntity({
    required this.parasiteLivestockDamageId,
    required this.parasiteLivestockId,
    required this.description,
    required this.position,
  });
}
