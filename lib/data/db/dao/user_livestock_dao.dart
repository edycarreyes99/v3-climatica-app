import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/user_livestock_entity.dart';

@dao
abstract class UserLivestockDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<UserLivestockEntity> list);

  /// Clears all stored userlivestock data.
  @Query('DELETE FROM UserLivestock')
  Future<void> clear();

  @transaction
  Future<void> syncUserLivestock(List<UserLivestockEntity> list) async {
    await clear();
    await insertAll(list);
  }

  @Query('SELECT * FROM UserLivestock ORDER BY id ASC')
  Future<List<UserLivestockEntity>> getAll();
}
