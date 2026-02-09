import 'package:v3_climatica_app/data/db/dao/user_crop_favorite_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_crop_favorite_entity.dart';

class UserCropFavoriteRepository {
  final UserCropFavoriteDao _dao;

  UserCropFavoriteRepository(this._dao);

  Future<bool> insert(UserCropFavoriteEntity userCropFavoriteEntity) async {
    final insert = await _dao.insert(userCropFavoriteEntity);
    return insert != null;
  }

  Future<void> syncUserCropFavorite(
    List<UserCropFavoriteEntity> userCropFavorites,
  ) {
    return _dao.syncUserCropFavorite(userCropFavorites);
  }

  Future<List<UserCropFavoriteEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<UserCropFavoriteEntity?> getByUserIdAndCropId(
    int userId,
    int cropId,
  ) async {
    return await _dao.getByUserIdAndCropId(userId, cropId);
  }

  Future<void> deleteByUserIdAndCropId(int userId, int cropId) async {
    await _dao.deleteByUserIdAndCropId(userId, cropId);
  }
}
