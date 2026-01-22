import 'package:v3_climatica_app/data/db/dao/user_disease_livestock_favorite_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_disease_livestock_favorite_entity.dart';

class UserDiseaseLivestockFavoriteRepository {
  final UserDiseaseLivestockFavoriteDao _dao;

  UserDiseaseLivestockFavoriteRepository(this._dao);

  Future<bool> insert(UserDiseaseLivestockFavoriteEntity userDiseaseLivestockFavoriteEntity) async {
    final insert = await _dao.insert(userDiseaseLivestockFavoriteEntity);
    return insert != null;
  }

  Future<void> syncUserDiseaseLivestockFavorite(
    List<UserDiseaseLivestockFavoriteEntity> userDiseaseLivestockFavorites,
  ) {
    return _dao.syncUserDiseaseLivestockFavorite(userDiseaseLivestockFavorites);
  }

  Future<List<UserDiseaseLivestockFavoriteEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<UserDiseaseLivestockFavoriteEntity?> getByUserIdAndDiseaseLivestockId(
    int userId,
    int diseaseLivestockId,
  ) async {
    return await _dao.getByUserIdAndDiseaseLivestockId(userId, diseaseLivestockId);
  }

  Future<void> deleteByUserIdAndDiseaseLivestockId(int userId, int diseaseLivestockId) async {
    await _dao.deleteByUserIdAndDiseaseLivestockId(userId, diseaseLivestockId);
  }
}
