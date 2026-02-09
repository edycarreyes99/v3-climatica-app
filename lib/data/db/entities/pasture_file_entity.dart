import 'package:floor/floor.dart';

@Entity(tableName: 'PastureFile', primaryKeys: ['pastureId', 'fileId'])
class PastureFileEntity {
  final int pastureId;
  final int fileId;
  final String imageUrl;

  PastureFileEntity({
    required this.pastureId,
    required this.fileId,
    required this.imageUrl,
  });
}
