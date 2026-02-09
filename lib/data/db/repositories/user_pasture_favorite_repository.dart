import 'package:v3_climatica_app/data/db/dao/user_pasture_favorite_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_pasture_favorite_entity.dart';

class UserPastureFavoriteRepository {
  final UserPastureFavoriteDao _dao;

  UserPastureFavoriteRepository(this._dao);

  Future<bool> insert(
    UserPastureFavoriteEntity userPastureFavoriteEntity,
  ) async {
    final insert = await _dao.insert(userPastureFavoriteEntity);
    return insert != null;
  }

  Future<void> syncUserPastureFavorite(
    List<UserPastureFavoriteEntity> userPastureFavorites,
  ) {
    return _dao.syncUserPastureFavorite(userPastureFavorites);
  }

  Future<List<UserPastureFavoriteEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<UserPastureFavoriteEntity?> getByUserIdAndPastureId(
    int userId,
    int pastureId,
  ) async {
    return await _dao.getByUserIdAndPastureId(userId, pastureId);
  }

  Future<void> deleteByUserIdAndPastureId(int userId, int pastureId) async {
    await _dao.deleteByUserIdAndPastureId(userId, pastureId);
  }
}
