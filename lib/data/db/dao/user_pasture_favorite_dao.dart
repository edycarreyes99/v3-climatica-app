import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/user_pasture_favorite_entity.dart';

@dao
abstract class UserPastureFavoriteDao {
  
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<int?> insert(UserPastureFavoriteEntity userPastureFavorite);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<UserPastureFavoriteEntity> userPastureFavorites);

  @Query('SELECT * FROM UserPastureFavorite')
  Future<List<UserPastureFavoriteEntity>> getAll();

  Future<void> syncUserPastureFavorite(
    List<UserPastureFavoriteEntity> userPastureFavorites,
  ) async {
    await clear();
    await insertAll(userPastureFavorites);
  }

  @Query('DELETE FROM UserPastureFavorite')
  Future<void> clear();

  @Query(
    'SELECT * FROM UserPastureFavorite '
    'WHERE userId = :userId AND pastureId = :pastureId',
  )
  Future<UserPastureFavoriteEntity?> getByUserIdAndPastureId(
    int userId,
    int pastureId,
  );

  @Query(
    'DELETE FROM UserPastureFavorite '
    'WHERE userId = :userId AND pastureId = :pastureId',
  )
  Future<void> deleteByUserIdAndPastureId(int userId, int pastureId);
}
