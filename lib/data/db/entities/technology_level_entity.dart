import 'package:floor/floor.dart';

@Entity(tableName: 'TechnologyLevel')
class TechnologyLevelEntity {
  @PrimaryKey()
  final int technologyLevelId;
  final String name;
  final bool status;

  TechnologyLevelEntity({
    required this.technologyLevelId,
    required this.name,
    required this.status,
  });
}
