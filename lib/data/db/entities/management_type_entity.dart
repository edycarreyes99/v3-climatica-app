import 'package:floor/floor.dart';

@Entity(tableName: 'ManagementType')
class ManagementTypeEntity {
  @PrimaryKey()
  final int managementTypeId;

  final String name;

  final bool status;

  ManagementTypeEntity({required this.managementTypeId, required this.name, required this.status});
}
