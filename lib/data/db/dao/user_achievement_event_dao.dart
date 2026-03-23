import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/user_achievement_event_entity.dart';

@dao
abstract class UserAchievementEventDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<UserAchievementEventEntity> list);

  @Query('DELETE FROM UserAchievementEvent')
  Future<void> clear();

  @transaction
  Future<void> syncUserAchievementEvent(
    List<UserAchievementEventEntity> list,
  ) async {
    await clear();
    await insertAll(list);
  }

  @Query('''
  SELECT DISTINCT a.*
  FROM UserAchievementEvent a
  WHERE a.UserId = :userId AND a.AchievementId = :achievementId
  ''')
  Future<List<UserAchievementEventEntity>> getByUserIdAchievementId(
    int userId,
    int achievementId,
  );
}
