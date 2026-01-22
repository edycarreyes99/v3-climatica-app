import 'package:floor/floor.dart';

@Entity(tableName: 'ParasiteFile', primaryKeys: ['parasiteId', 'fileId'])
class ParasiteFileEntity {
  final int parasiteId;
  final int fileId;
  final String imageUrl;

  ParasiteFileEntity({required this.parasiteId, required this.fileId, required this.imageUrl});
}
