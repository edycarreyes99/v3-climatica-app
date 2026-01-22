import 'package:floor/floor.dart';

@Entity(
  tableName: 'LivestockCharacteristic',
  primaryKeys: ['livestockCharacteristicId', 'livestockId', 'livestockCharacteristicTypeId'],
)
class LivestockCharacteristicEntity {
  final int livestockCharacteristicId;
  final int livestockId;
  final int livestockCharacteristicTypeId;
  final String description;
  final bool status;

  LivestockCharacteristicEntity({
    required this.livestockCharacteristicId,
    required this.livestockId,
    required this.livestockCharacteristicTypeId,
    required this.description,
    required this.status,
  });
}
