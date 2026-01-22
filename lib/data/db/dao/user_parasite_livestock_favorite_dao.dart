import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/user_parasite_livestock_favorite_entity.dart';

@dao
abstract class UserParasiteLivestockFavoriteDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<int?> insert(UserParasiteLivestockFavoriteEntity userParasiteLivestockFavorite);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<UserParasiteLivestockFavoriteEntity> userParasiteLivestockFavorites);

  @Query('SELECT * FROM UserParasiteLivestockFavorite')
  Future<List<UserParasiteLivestockFavoriteEntity>> getAll();

  Future<void> syncUserParasiteLivestockFavorite(
    List<UserParasiteLivestockFavoriteEntity> userParasiteLivestockFavorites,
  ) async {
    await clear();
    await insertAll(userParasiteLivestockFavorites);
  }

  @Query('DELETE FROM UserParasiteLivestockFavorite')
  Future<void> clear();

  @Query(
    'SELECT * FROM UserParasiteLivestockFavorite WHERE userId = :userId AND parasiteLivestockId = :parasiteLivestockId',
  )
  Future<UserParasiteLivestockFavoriteEntity?> getByUserIdAndParasiteLivestockId(
    int userId,
    int parasiteLivestockId,
  );

  @Query(
    'DELETE FROM UserParasiteLivestockFavorite WHERE userId = :userId AND parasiteLivestockId = :parasiteLivestockId',
  )
  Future<void> deleteByUserIdAndParasiteLivestockId(int userId, int parasiteLivestockId);
}
