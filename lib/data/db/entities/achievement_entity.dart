import 'package:floor/floor.dart';

@Entity(tableName: 'Achievement')
class AchievementEntity {
  @primaryKey
  final int achievementId;
  final String name;
  final String description;
  final String imagenUrl;
  final String iconUrl;
  final bool firstAchievement;
  final int achievementTypeId;

  AchievementEntity({
    required this.achievementId,
    required this.name,
    required this.description,
    required this.imagenUrl,
    required this.iconUrl,
    required this.firstAchievement,
    required this.achievementTypeId,
  });
}
