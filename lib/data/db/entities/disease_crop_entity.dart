import 'package:floor/floor.dart';

@Entity(tableName: 'DiseaseCrop')
class DiseaseCropEntity {
  @PrimaryKey()
  final int diseaseCropId;

  final String name;

  final String scientificallyName;

  final String description;

  final String symptom;

  final String controlMeasure;

  final bool status;

  final String? thumbnail;

  DiseaseCropEntity({
    required this.diseaseCropId,
    required this.name,
    required this.scientificallyName,
    required this.description,
    required this.symptom,
    required this.controlMeasure,
    required this.status,
    this.thumbnail
  });
}
