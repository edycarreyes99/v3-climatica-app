import 'package:v3_climatica_app/data/db/dao/user_achievement_event_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_achievement_event_entity.dart';

class UserAchievementEventRepository {
  final UserAchievementEventDao _dao;

  UserAchievementEventRepository(this._dao);

  Future<void> syncUserAchievementEvent(
    List<UserAchievementEventEntity> list,
  ) async {
    await _dao.syncUserAchievementEvent(list);
  }

  Future<List<UserAchievementEventEntity>> loadUserAchievementEvent(
    int userId,
    int achievementId,
  ) async {
    return await _dao.getByUserIdAchievementId(userId, achievementId);
  }
}
