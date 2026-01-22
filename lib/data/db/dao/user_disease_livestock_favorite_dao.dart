import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/user_disease_livestock_favorite_entity.dart';

@dao
abstract class UserDiseaseLivestockFavoriteDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<int?> insert(UserDiseaseLivestockFavoriteEntity userDiseaseLivestockFavorite);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<UserDiseaseLivestockFavoriteEntity> userDiseaseLivestockFavorites);

  @Query('SELECT * FROM UserDiseaseLivestockFavorite')
  Future<List<UserDiseaseLivestockFavoriteEntity>> getAll();

  Future<void> syncUserDiseaseLivestockFavorite(
    List<UserDiseaseLivestockFavoriteEntity> userDiseaseLivestockFavorites,
  ) async {
    await clear();
    await insertAll(userDiseaseLivestockFavorites);
  }

  @Query('DELETE FROM UserDiseaseLivestockFavorite')
  Future<void> clear();

  @Query(
    'SELECT * FROM UserDiseaseLivestockFavorite WHERE userId = :userId AND diseaseLivestockId = :diseaseLivestockId',
  )
  Future<UserDiseaseLivestockFavoriteEntity?> getByUserIdAndDiseaseLivestockId(
    int userId,
    int diseaseLivestockId,
  );

  @Query(
    'DELETE FROM UserDiseaseLivestockFavorite WHERE userId = :userId AND diseaseLivestockId = :diseaseLivestockId',
  )
  Future<void> deleteByUserIdAndDiseaseLivestockId(int userId, int diseaseLivestockId);
}
