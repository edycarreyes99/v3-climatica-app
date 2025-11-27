import 'package:v3_climatica_app/data/db/dao/user_livestock_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_livestock_entity.dart';

class UserLivestockRepository {
  final UserLivestockDao _dao;

  UserLivestockRepository(this._dao);

  Future<List<UserLivestockEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncUserLivestock(List<UserLivestockEntity> list) async {
    return _dao.syncUserLivestock(list);
  }

  Future<void> updateUserLivestock(List<UserLivestockEntity> list) async {
    return _dao.updateUserLivestock(list);
  }
}
