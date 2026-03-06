import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/achievement_entity.dart';

@dao
abstract class AchievementDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<AchievementEntity> list);

  @Query('SELECT * FROM Achievement')
  Future<List<AchievementEntity>> getAll();

  @Query('SELECT * FROM Achievement WHERE achievementId = :achievementId')
  Future<AchievementEntity?> getById(int achievementId);

  @Query('DELETE FROM Achievement')
  Future<void> clear();

  @transaction
  Future<void> syncAchievement(List<AchievementEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('''
  SELECT DISTINCT a.*
  FROM Achievement a
  INNER JOIN UserAchievement ua ON ua.AchievementId = a.AchievementId
  WHERE ua.userId = :userId
  ''')
  Future<List<AchievementEntity>> getByUserId(int userId);


}
