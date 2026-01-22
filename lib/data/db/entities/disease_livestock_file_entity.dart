import 'package:floor/floor.dart';

@Entity(tableName: 'DiseaseLivestockFile', primaryKeys: ['diseaseLivestockId', 'fileId'])
class DiseaseLivestockFileEntity {
  final int diseaseLivestockId;
  final int fileId;
  final String imageUrl;

  DiseaseLivestockFileEntity({
    required this.diseaseLivestockId,
    required this.fileId,
    required this.imageUrl,
  });
}
