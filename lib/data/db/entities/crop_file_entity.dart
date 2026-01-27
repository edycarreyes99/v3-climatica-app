import 'package:floor/floor.dart';

@Entity(tableName: 'CropFile', primaryKeys: ['cropId', 'fileId'])
class CropFileEntity {
  final int cropId;
  final int fileId;
  final String imageUrl;

  CropFileEntity({
    required this.cropId,
    required this.fileId,
    required this.imageUrl,
  });
}
