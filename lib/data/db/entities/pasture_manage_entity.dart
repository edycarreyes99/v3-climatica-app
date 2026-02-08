import 'package:floor/floor.dart';

@Entity(
  tableName: 'PastureManage',
  primaryKeys: ['pastureManageId', 'pastureId', 'pastureTypeManageId'],
)
class PastureManageEntity {
  final int pastureManageId;
  final int pastureId;
  final int pastureTypeManageId;
  final String description;
  final int position;

  PastureManageEntity({
    required this.pastureManageId,
    required this.pastureId,
    required this.pastureTypeManageId,
    required this.description,
    required this.position,
  });
}
