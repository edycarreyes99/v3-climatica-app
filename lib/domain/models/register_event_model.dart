import 'package:v3_climatica_app/data/db/entities/user_achievement_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_achievement_event_entity.dart';

class RegisterEventResult {
  final List<UserAchievementEntity> userAchievements;
  final List<UserAchievementEventEntity> userAchievementEvents;

  RegisterEventResult({
    required this.userAchievements,
    required this.userAchievementEvents,
  });
}
