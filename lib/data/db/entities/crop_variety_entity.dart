import 'package:floor/floor.dart';

@Entity(tableName: 'CropVariety', primaryKeys: ['cropVarietyId', 'cropId'])
class CropVarietyEntity {
  final int cropVarietyId;

  final int cropId;

  final String name;

  final bool status;

  CropVarietyEntity({
    required this.cropVarietyId,
    required this.cropId,
    required this.name,
    required this.status,
  });
}
