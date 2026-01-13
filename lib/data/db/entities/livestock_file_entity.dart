import 'package:floor/floor.dart';

@Entity(tableName: 'LivestockFile', primaryKeys: ['livestockId', 'fileId'])
class LivestockFileEntity {
  final int livestockId;
  final int fileId;
  final String imageUrl;

  LivestockFileEntity({required this.livestockId, required this.fileId, required this.imageUrl});
}
