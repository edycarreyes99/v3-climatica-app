import 'package:floor/floor.dart';

@Entity(tableName: 'PastureManageType')
class PastureManageTypeEntity {
  @primaryKey
  final int pastureTypeManageId;
  final String name;
  final bool status;

  PastureManageTypeEntity({
    required this.pastureTypeManageId,
    required this.name,
    required this.status,
  });
}
