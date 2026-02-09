import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/user_crop_favorite_entity.dart';

@dao
abstract class UserCropFavoriteDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<int?> insert(UserCropFavoriteEntity userCropFavorite);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<UserCropFavoriteEntity> userCropFavorites);

  @Query('SELECT * FROM UserCropFavorite')
  Future<List<UserCropFavoriteEntity>> getAll();

  Future<void> syncUserCropFavorite(
    List<UserCropFavoriteEntity> userCropFavorites,
  ) async {
    await clear();
    await insertAll(userCropFavorites);
  }

  @Query('DELETE FROM UserCropFavorite')
  Future<void> clear();

  @Query(
    'SELECT * FROM UserCropFavorite WHERE userId = :userId AND cropId = :cropId',
  )
  Future<UserCropFavoriteEntity?> getByUserIdAndCropId(int userId, int cropId);

  @Query(
    'DELETE FROM UserCropFavorite WHERE userId = :userId AND cropId = :cropId',
  )
  Future<void> deleteByUserIdAndCropId(int userId, int cropId);
}
