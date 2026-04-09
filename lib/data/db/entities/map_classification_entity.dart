import 'package:floor/floor.dart';

@Entity(tableName: 'MapClassificationEntity')
class MapClassificationEntity {
  @primaryKey
  final int mapClassificationId;
  final int mapTypeId;
  final String name;
  final String description;
  final int homologation;
  final bool status;

  MapClassificationEntity({
    required this.mapClassificationId,
    required this.mapTypeId,
    required this.name,
    required this.description,
    required this.homologation,
    required this.status,
  });
}
