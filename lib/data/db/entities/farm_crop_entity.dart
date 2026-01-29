import 'package:floor/floor.dart';

@Entity(tableName: 'FarmCrop' , primaryKeys: ['farmId', 'cropId'])
class FarmCropEntity {
  final int farmId;
  final int cropId;

  FarmCropEntity({
    required this.farmId,
    required this.cropId,
  });
}
