import 'package:floor/floor.dart';

@Entity(tableName: 'FarmCrop')
class FarmCropEntity {
  @PrimaryKey()
  final int farmCropId;
  final int farmId;
  final int cropId;
  final int? cropVarietyId;

  FarmCropEntity({
    required this.farmCropId,
    required this.farmId,
    required this.cropId,
    required this.cropVarietyId,
  });
}
