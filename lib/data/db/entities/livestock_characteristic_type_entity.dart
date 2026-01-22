import 'package:floor/floor.dart';

@Entity(tableName: 'LivestockCharacteristicType')
class LivestockCharacteristicTypeEntity {
  @PrimaryKey()
  final int livestockCharacteristicTypeId;
  final String name;
  final bool status;

  LivestockCharacteristicTypeEntity({
    required this.livestockCharacteristicTypeId,
    required this.name,
    required this.status,
  });
}
