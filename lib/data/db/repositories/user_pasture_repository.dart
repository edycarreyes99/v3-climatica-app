import 'package:v3_climatica_app/data/db/dao/user_pasture_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_pasture_entity.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';

class UserPastureRepository {
  final UserPastureDao _dao;
  final AuthPreferences _authPreferences;

  UserPastureRepository(this._dao,this._authPreferences);

  Future<List<UserPastureEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncUserPasture(List<UserPastureEntity> list) {
    return _dao.syncUserPasture(list);
  }

  Future<void> updateUserPasture(List<int> pastureIds) {

    final userId = _authPreferences.getUserId();

    // Create UserPastureEntity list from pastureIds
    final userPastureEntityList = pastureIds
        .map((id) => UserPastureEntity(
              userId: userId!,
              pastureId: id,
              status: true,
            ))
        .toList();


    return _dao.updateUserPasture(userPastureEntityList);
  }

   
}
