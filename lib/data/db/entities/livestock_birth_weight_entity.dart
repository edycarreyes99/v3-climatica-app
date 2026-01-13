import 'package:floor/floor.dart';

@Entity(tableName: 'LivestockBirthWeight', primaryKeys: ['livestockId', 'genderId'])
class LivestockBirthWeightEntity {
  final int livestockId;
  final int genderId;
  final double min;
  final double max;

  LivestockBirthWeightEntity({
    required this.livestockId,
    required this.genderId,
    required this.min,
    required this.max,
  });
}
