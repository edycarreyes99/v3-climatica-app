import 'package:floor/floor.dart';

@Entity(
  tableName: 'UserAchievementEvent',
  primaryKeys: ['userId', 'achievementId', 'eventId'],
)
class UserAchievementEventEntity {
  
  final int userId;
  final int achievementId;
  final int eventId;
  final int quantity;
  final bool status;

  UserAchievementEventEntity({
    required this.userId,
    required this.achievementId,
    required this.eventId,
    required this.quantity,
    required this.status,
  });
}
