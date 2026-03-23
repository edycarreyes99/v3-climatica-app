import 'package:v3_climatica_app/data/db/dao/event_dao.dart';
import 'package:v3_climatica_app/data/db/entities/event_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_achievement_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_achievement_event_entity.dart';
import 'package:v3_climatica_app/data/db/queries/achievement_event_query.dart';

class EventRepository {
  final EventDao _dao;

  EventRepository(this._dao);

  Future<void> syncEvent(List<EventEntity> list) async {
    await _dao.syncEvent(list);
  }

  Future<List<AchievementEventQuery>> getAllByAchievementId(int achievementId) async {
    return await _dao.getAllByAchievementId(achievementId);
  }


  Future<void> registerEvent(List<UserAchievementEventEntity> userAchivementEvent,List<UserAchievementEntity> userAchievement) async {
    return await _dao.registerEvent(userAchivementEvent,userAchievement);
  }
}
