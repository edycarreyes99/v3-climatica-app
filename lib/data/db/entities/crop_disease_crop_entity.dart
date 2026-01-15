import 'package:floor/floor.dart';

@Entity(tableName: 'CropDiseaseCrop', primaryKeys: ['cropId', 'diseaseCropId'])
class CropDiseaseCropEntity {
  final int cropId;
  final int diseaseCropId;

  CropDiseaseCropEntity({required this.cropId, required this.diseaseCropId});
}
