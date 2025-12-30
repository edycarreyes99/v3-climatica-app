import 'package:floor/floor.dart';

@Entity(tableName: 'DiseaseCropFile', primaryKeys: ['diseaseCropId', 'fileId'])
class DiseaseCropFileEntity {
  final int diseaseCropId;

  final int fileId;

  final String imageUrl;

  DiseaseCropFileEntity({
    required this.diseaseCropId,
    required this.fileId,
    required this.imageUrl,
  });
}
