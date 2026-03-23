import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/achievement_event_entity.dart';

@dao
abstract class AchievementEventDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<AchievementEventEntity> list);

  @Query('SELECT * FROM AchievementEvent')
  Future<List<AchievementEventEntity>> getAll();

  @Query('DELETE FROM AchievementEvent')
  Future<void> clear();

  @transaction
  Future<void> syncAchievementEvent(List<AchievementEventEntity> list) async {
    await clear();
    await insertAll(list);
  }
}
