import 'package:floor/floor.dart';

@Entity(tableName: 'LivestockManagement')
class LivestockManagementEntity {
  @PrimaryKey()
  final int livestockManagementId;
  final int livestockId;
  final int technologyLevelId;
  final int managementTypeId;
  final int position;
  final String description;

  LivestockManagementEntity({
    required this.livestockManagementId,
    required this.livestockId,
    required this.technologyLevelId,
    required this.managementTypeId,
    required this.position,
    required this.description,
  });
}
