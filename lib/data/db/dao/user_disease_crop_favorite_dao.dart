import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/user_disease_crop_favorite_entity.dart';

@dao
abstract class UserDiseaseCropFavoriteDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<int?> insert(UserDiseaseCropFavoriteEntity userDiseaseCropFavorite);

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<UserDiseaseCropFavoriteEntity> userDiseaseCropFavorites);

  @Query('SELECT * FROM UserDiseaseCropFavorite')
  Future<List<UserDiseaseCropFavoriteEntity>> getAll();

  @Query('DELETE FROM UserDiseaseCropFavorite')
  Future<void> clear();

  @transaction
  Future<void> syncUserDiseaseCropFavorite(
    List<UserDiseaseCropFavoriteEntity> userDiseaseCropFavorites,
  ) async {
    await clear();
    await insertAll(userDiseaseCropFavorites);
  }

  @Query(
    'SELECT * FROM UserDiseaseCropFavorite WHERE userId = :userId AND diseaseCropId = :diseaseCropId',
  )
  Future<UserDiseaseCropFavoriteEntity?> getByUserIdAndDiseaseCropId(
    int userId,
    int diseaseCropId,
  );

  @Query('DELETE FROM UserDiseaseCropFavorite WHERE userId = :userId AND diseaseCropId = :diseaseCropId')
  Future<void> deleteByUserIdAndDiseaseCropId(int userId, int diseaseCropId);
}
