import 'package:v3_climatica_app/data/db/dao/achievement_dao.dart';
import 'package:v3_climatica_app/data/db/entities/achievement_entity.dart';

class AchievementRepository {
  final AchievementDao _dao;

  AchievementRepository(this._dao);

  Future<void> syncAchievement(List<AchievementEntity> list) async {
    await _dao.syncAchievement(list);
  }

  Future<List<AchievementEntity>> getUserAchievementByUserId(int userId) async {
    return await _dao.getByUserId(userId);
  }

  Future<List<AchievementEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<AchievementEntity?> getById(int id) async {
    return await _dao.getById(id);
  }
}
