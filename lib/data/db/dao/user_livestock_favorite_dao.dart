import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/user_livestock_favorite_entity.dart';

@dao
abstract class UserLivestockFavoriteDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<int?> insert(UserLivestockFavoriteEntity userLivestockFavorite);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<UserLivestockFavoriteEntity> userLivestockFavorites);

  @Query('SELECT * FROM UserLivestockFavorite')
  Future<List<UserLivestockFavoriteEntity>> getAll();

  Future<void> syncUserLivestockFavorite(
    List<UserLivestockFavoriteEntity> userLivestockFavorites,
  ) async {
    await clear();
    await insertAll(userLivestockFavorites);
  }

  @Query('DELETE FROM UserLivestockFavorite')
  Future<void> clear();

  @Query(
    'SELECT * FROM UserLivestockFavorite WHERE userId = :userId AND livestockId = :livestockId',
  )
  Future<UserLivestockFavoriteEntity?> getByUserIdAndLivestockId(
    int userId,
    int livestockId,
  );

  @Query('DELETE FROM UserLivestockFavorite WHERE userId = :userId AND livestockId = :livestockId')
  Future<void> deleteByUserIdAndLivestockId(int userId, int livestockId);
}
