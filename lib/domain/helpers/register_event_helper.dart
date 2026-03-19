import 'package:v3_climatica_app/data/api/dtos/achievement/register_event_response.dart';
import 'package:v3_climatica_app/data/db/entities/user_achievement_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_achievement_event_entity.dart';
import 'package:v3_climatica_app/domain/models/register_event_model.dart';

class RegisterEventHelper {
  static RegisterEventResult mapToEntities(
    RegisterEventDataResponse? response,
    int userId,
  ) {
    if (response == null) {
      return RegisterEventResult(
        userAchievements: [],
        userAchievementEvents: [],
      );
    }

    final userAchievements = response.userAchievements.isNotEmpty
        ? response.userAchievements.map((item) {
            return UserAchievementEntity(
              userId: userId,
              achievementId: item.achievementId,
              earnedAt: item.earnedAt.toIso8601String(),
            );
          }).toList()
        : <UserAchievementEntity>[];

    final userAchievementEvents = response.userAchievementEvents.isNotEmpty
        ? response.userAchievementEvents.map((item) {
            return UserAchievementEventEntity(
              userId: userId,
              achievementId: item.achievementId,
              eventId: item.eventId,
              quantity: item.quantity,
              status: item.status,
            );
          }).toList()
        : <UserAchievementEventEntity>[];

    return RegisterEventResult(
      userAchievements: userAchievements,
      userAchievementEvents: userAchievementEvents,
    );
  }
}
