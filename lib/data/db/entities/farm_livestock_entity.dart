import 'package:floor/floor.dart';

@Entity(tableName: 'FarmLivestock', primaryKeys: ['farmId', 'livestockId'])
class FarmLivestockEntity {
  final int farmId;
  final int livestockId;

  FarmLivestockEntity({
    required this.farmId,
    required this.livestockId,
  });
}
