import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/event_entity.dart';

@dao
abstract class EventDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<EventEntity> list);

  @Query('DELETE FROM Event')
  Future<void> clear();

  @transaction
  Future<void> syncEvent(List<EventEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('''
         SELECT e.*
         FROM Event e
         INNER JOIN AchievementEvent ae ON ae.eventId = e.eventId
         WHERE ae.achievementId = :achievementId
         ''')
  Future<List<EventEntity>> getAllByAchievementId(int achievementId);
}
