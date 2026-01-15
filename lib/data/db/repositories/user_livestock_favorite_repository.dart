import 'package:v3_climatica_app/data/db/dao/user_livestock_favorite_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_livestock_favorite_entity.dart';

class UserLivestockFavoriteRepository {
  final UserLivestockFavoriteDao _dao;

  UserLivestockFavoriteRepository(this._dao);

  Future<bool> insert(UserLivestockFavoriteEntity userLivestockFavoriteEntity) async {
    final insert = await _dao.insert(userLivestockFavoriteEntity);
    return insert != null;
  }

  Future<void> syncUserLivestockFavorite(List<UserLivestockFavoriteEntity> userLivestockFavorites) {
    return _dao.syncUserLivestockFavorite(userLivestockFavorites);
  }

  Future<List<UserLivestockFavoriteEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<UserLivestockFavoriteEntity?> getByUserIdAndLivestockId(
    int userId,
    int livestockId,
  ) async {
    return await _dao.getByUserIdAndLivestockId(userId, livestockId);
  }

  Future<void> deleteByUserIdAndLivestockId(int userId, int livestockId) async {
    await _dao.deleteByUserIdAndLivestockId(userId, livestockId);
  }
}
