import 'package:floor/floor.dart';

@Entity(tableName: 'Pest')
class PestEntity {
  @PrimaryKey()
  final int pestId;

  final String name;

  final String description;

  final String scientificallyName;

  final String damageCause;

  final String controlMeasures;

  final bool status;

  final String? thumbnail;

  PestEntity({
    required this.pestId,
    required this.name,
    required this.scientificallyName,
    required this.description,
    required this.damageCause,
    required this.controlMeasures,
    required this.status,
    this.thumbnail
  });
}
