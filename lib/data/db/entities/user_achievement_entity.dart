import 'package:floor/floor.dart';

@Entity(tableName: 'UserAchievement', primaryKeys: ['userId', 'achievementId'])
class UserAchievementEntity {
  final int userId;
  final int achievementId;
  final String earnedAt;

  UserAchievementEntity({
    required this.userId,
    required this.achievementId,
    required this.earnedAt,
  });
}
