import 'package:floor/floor.dart';

@Entity(tableName: 'PestFile', primaryKeys: ['pestId', 'fileId'])
class PestFileEntity {
  final int pestId;

  final int fileId;

  final String imageUrl;

  PestFileEntity({required this.pestId, required this.fileId, required this.imageUrl});
}
