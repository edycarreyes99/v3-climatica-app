import 'package:floor/floor.dart';

@Entity(
  tableName: 'ParasiteLivestock',
  primaryKeys: ['parasiteLivestockId', 'parasiteLivestockClassificationId'],
)
class ParasiteLivestockEntity {
  final int parasiteLivestockId;
  final int parasiteLivestockClassificationId;

  final String name;
  final String scientificallyName;
  final bool status;
  final String? thumbnail;

  ParasiteLivestockEntity({
    required this.parasiteLivestockId,
    required this.name,
    required this.parasiteLivestockClassificationId,
    required this.scientificallyName,
    required this.status,
    this.thumbnail,
  });
}
