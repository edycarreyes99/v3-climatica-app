import 'package:v3_climatica_app/data/db/dao/user_pest_favorite_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_pest_favorite_entity.dart';

class UserPestFavoriteRepository {
  final UserPestFavoriteDao _dao;

  UserPestFavoriteRepository(this._dao);

  Future<List<UserPestFavoriteEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<void> syncUserPestFavorite(List<UserPestFavoriteEntity> list) async {
    await _dao.syncUserPestFavorite(list);
  }

  Future<bool> insert(UserPestFavoriteEntity entity) async {
    final result = await _dao.insert(entity);
    return result != null;
  }

  Future<UserPestFavoriteEntity?> getByUserIdAndPestId(int userId, int pestId) async {
    return await _dao.getByUserIdAndPestId(userId, pestId);
  }

  Future<void> deleteByUserIdAndPestId(int userId, int pestId) async {
    await _dao.deleteByUserIdAndPestId(userId, pestId);
  }
}
