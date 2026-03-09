import 'package:v3_climatica_app/data/db/dao/achievement_event_dao.dart';
import 'package:v3_climatica_app/data/db/entities/achievement_event_entity.dart';

class AchievementEventRepository {
  final AchievementEventDao _dao;

  AchievementEventRepository(this._dao);

  Future<void> syncAchievementEvent(List<AchievementEventEntity> list) async {
    await _dao.syncAchievementEvent(list);
  }

}
