import 'package:floor/floor.dart';

@Entity(tableName: 'PestCrop', primaryKeys: ['pestId', 'cropId'])
class PestCropEntity {
  final int pestId;
  final int cropId;

  PestCropEntity({required this.pestId, required this.cropId});
}
