import 'package:v3_climatica_app/data/db/dao/user_livestock_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_livestock_entity.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';

class UserLivestockRepository {
  final UserLivestockDao _dao;
  final AuthPreferences _authPreferences;

  UserLivestockRepository(this._dao, this._authPreferences);

  Future<List<UserLivestockEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncUserLivestock(List<UserLivestockEntity> list) {
    return _dao.syncUserLivestock(list);
  }

  Future<void> updateUserLivestock(List<int> livestockIds) {

    final userId = _authPreferences.getUserId();

    // Create UserlivestockEntity list from livestockIds
    final userlivestockEntityList = livestockIds
        .map((id) => UserLivestockEntity(
              userId: userId!,
              livestockId: id,
              status: true,
            ))
        .toList();

    return _dao.updateUserLivestock(userlivestockEntityList);
  }

}
