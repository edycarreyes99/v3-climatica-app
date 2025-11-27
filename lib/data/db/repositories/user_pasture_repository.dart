import 'package:v3_climatica_app/data/db/dao/user_pasture_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_pasture_entity.dart';

class UserPastureRepository {
  final UserPastureDao _dao;

  UserPastureRepository(this._dao);

  Future<List<UserPastureEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncUserPasture(List<UserPastureEntity> list) async {
    return _dao.syncUserPasture(list);
  }

  Future<void> updateUserPasture(List<UserPastureEntity> list) async {
    return _dao.updateUserPasture(list);
  }
}
