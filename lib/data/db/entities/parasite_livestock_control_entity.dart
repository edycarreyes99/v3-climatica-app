import 'package:floor/floor.dart';

@Entity(
  tableName: 'ParasiteLivestockControl',
  primaryKeys: [
    'parasiteLivestockControlId',
    'parasiteLivestockId',
    'parasiteLivestockControlTypeId',
  ],
)
class ParasiteLivestockControlEntity {
  final int parasiteLivestockControlId;

  final int parasiteLivestockId;
  final int parasiteLivestockControlTypeId;
  final String description;
  final int position;

  ParasiteLivestockControlEntity({
    required this.parasiteLivestockControlId,
    required this.parasiteLivestockId,
    required this.parasiteLivestockControlTypeId,
    required this.description,
    required this.position,
  });
}
