import 'package:v3_climatica_app/data/db/dao/user_disease_crop_favorite_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_disease_crop_favorite_entity.dart';

class UserDiseaseCropFavoriteRepository {
  final UserDiseaseCropFavoriteDao _dao;

  UserDiseaseCropFavoriteRepository(this._dao);

  Future<List<UserDiseaseCropFavoriteEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<void> syncUserDiseaseCropFavorite(List<UserDiseaseCropFavoriteEntity> list) async {
    await _dao.syncUserDiseaseCropFavorite(list);
  }

  Future<bool> insert(UserDiseaseCropFavoriteEntity entity) async {
    final result = await _dao.insert(entity);
    return result != null;
  }

  Future<UserDiseaseCropFavoriteEntity?> getByUserIdAndDiseaseCropId(int userId, int diseaseCropId) async {
    return await _dao.getByUserIdAndDiseaseCropId(userId, diseaseCropId);
  }

  Future<void> deleteByUserIdAndDiseaseId(int userId, int diseaseId) async {
    await _dao.deleteByUserIdAndDiseaseCropId(userId, diseaseId);
  }
}
