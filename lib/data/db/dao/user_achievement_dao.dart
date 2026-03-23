import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/user_achievement_entity.dart';

@dao
abstract class UserAchievementDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<UserAchievementEntity> list);

  @Query('DELETE FROM UserAchievement')
  Future<void> clear();

  @transaction
  Future<void> syncUserAchievement(List<UserAchievementEntity> list) async {
    await clear();
    await insertAll(list);
  }
  
}
