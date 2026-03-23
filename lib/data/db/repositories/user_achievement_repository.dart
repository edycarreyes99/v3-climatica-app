import 'package:v3_climatica_app/data/db/dao/user_achievement_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_achievement_entity.dart';

class UserAchievementRepository {
  final UserAchievementDao _dao;

  UserAchievementRepository(this._dao);

  Future<void> syncUserAchievement(List<UserAchievementEntity> list) async {
    await _dao.syncUserAchievement(list);
  }
}
