import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/sowing_calendar_entity.dart';

@dao
abstract class SowingCalendarDao {
  @Query('SELECT * FROM SowingCalendar')
  Future<List<SowingCalendarEntity>> getAll();

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<SowingCalendarEntity> entities);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertSowingCalendar(SowingCalendarEntity entity);

  @Query('DELETE FROM SowingCalendar')
  Future<void> clear();

  @transaction
  Future<void> syncSowingCalendar(List<SowingCalendarEntity> entities) async {
    await clear();
    await insertAll(entities);
  }
}
