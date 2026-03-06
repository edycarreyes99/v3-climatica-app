import 'package:floor/floor.dart';

@Entity(tableName: 'Achievement')
class AchievementEntity {
  @primaryKey
  final int achievementId;

  final String name;
  final int achievementTypeId;

  AchievementEntity({
    required this.achievementId,
    required this.name,
    required this.achievementTypeId,
  });
}
