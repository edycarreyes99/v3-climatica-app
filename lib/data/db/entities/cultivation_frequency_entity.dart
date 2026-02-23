import 'package:floor/floor.dart';

@Entity(tableName: 'CultivationFrequency')
class CultivationFrequencyEntity {
  @primaryKey
  final int cultivationFrequencyId;
  final String name;
  final String? description;
  final bool status;

  CultivationFrequencyEntity({
    required this.cultivationFrequencyId,
    required this.name,
    this.description,
    required this.status,
  });
}
