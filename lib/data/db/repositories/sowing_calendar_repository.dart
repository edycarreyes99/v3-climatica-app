import 'package:v3_climatica_app/data/db/dao/sowing_calendar_dao.dart';
import 'package:v3_climatica_app/data/db/entities/sowing_calendar_entity.dart';

class SowingCalendarRepository {
  final SowingCalendarDao _dao;

  SowingCalendarRepository(this._dao);

  Future<List<SowingCalendarEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<void> syncSowingCalendar(List<SowingCalendarEntity> entities) async {
    await _dao.syncSowingCalendar(entities);
  }

  Future<void> insertSowingCalendar(SowingCalendarEntity entity) async {
    await _dao.insertSowingCalendar(entity);
  }
}
