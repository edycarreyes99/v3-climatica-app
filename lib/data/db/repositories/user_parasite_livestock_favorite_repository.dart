import 'package:v3_climatica_app/data/db/dao/user_parasite_livestock_favorite_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_parasite_livestock_favorite_entity.dart';

class UserParasiteLivestockFavoriteRepository {
  final UserParasiteLivestockFavoriteDao _dao;

  UserParasiteLivestockFavoriteRepository(this._dao);

  Future<bool> insert(UserParasiteLivestockFavoriteEntity userParasiteLivestockFavoriteEntity) async {
    final insert = await _dao.insert(userParasiteLivestockFavoriteEntity);
    return insert != null;
  }

  Future<void> syncUserParasiteLivestockFavorite(
    List<UserParasiteLivestockFavoriteEntity> userParasiteLivestockFavorites,
  ) {
    return _dao.syncUserParasiteLivestockFavorite(userParasiteLivestockFavorites);
  }

  Future<List<UserParasiteLivestockFavoriteEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<UserParasiteLivestockFavoriteEntity?> getByUserIdAndParasiteLivestockId(
    int userId,
    int parasiteLivestockId,
  ) async {
    return await _dao.getByUserIdAndParasiteLivestockId(userId, parasiteLivestockId);
  }

  Future<void> deleteByUserIdAndParasiteLivestockId(int userId, int parasiteLivestockId) async {
    await _dao.deleteByUserIdAndParasiteLivestockId(userId, parasiteLivestockId);
  }
}
