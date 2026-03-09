import 'package:v3_climatica_app/data/db/dao/event_dao.dart';
import 'package:v3_climatica_app/data/db/entities/event_entity.dart';

class EventRepository {
  final EventDao _dao;

  EventRepository(this._dao);

  Future<void> syncEvent(List<EventEntity> list) async {
    await _dao.syncEvent(list);
  }

  Future<List<EventEntity>> getAllByAchievementId(int achievementId) async {
    return await _dao.getAllByAchievementId(achievementId);
  }
}
