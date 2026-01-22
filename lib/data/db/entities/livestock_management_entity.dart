import 'package:floor/floor.dart';

@Entity(tableName: 'LivestockManagement')
class LivestockManagementEntity {
  @PrimaryKey()
  final int livestockManagementId;
  final int livestockId;
  final int technologyLevelId;
  final int orientationId;
  final int position;
  final String description;

  LivestockManagementEntity({
    required this.livestockManagementId,
    required this.livestockId,
    required this.technologyLevelId,
    required this.orientationId,
    required this.position,
    required this.description,
  });
}
