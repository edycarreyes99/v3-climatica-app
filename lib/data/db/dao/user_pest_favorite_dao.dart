import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/user_pest_favorite_entity.dart';

@dao
abstract class UserPestFavoriteDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<int?> insert(UserPestFavoriteEntity userPestFavorite);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<UserPestFavoriteEntity> userPestFavorites);

  @Query('SELECT * FROM UserPestFavorite')
  Future<List<UserPestFavoriteEntity>> getAll();

  @Query('DELETE FROM UserPestFavorite')
  Future<void> clear();

  @transaction
  Future<void> syncUserPestFavorite(
    List<UserPestFavoriteEntity> userPestFavorites,
  ) async {
    await clear();
    await insertAll(userPestFavorites);
  }

  @Query(
    'SELECT * FROM UserPestFavorite WHERE userId = :userId AND pestId = :pestId',
  )
  Future<UserPestFavoriteEntity?> getByUserIdAndPestId(
    int userId,
    int pestId,
  );

  @Query('DELETE FROM UserPestFavorite WHERE userId = :userId AND pestId = :pestId')
  Future<void> deleteByUserIdAndPestId(int userId, int pestId);
}
