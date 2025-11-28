import 'package:v3_climatica_app/data/db/dao/user_type_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_type_entity.dart';

class UserTypeRepository {
  final UserTypeDao _dao;

  UserTypeRepository(this._dao);

  Future<List<UserTypeEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncUserType(List<UserTypeEntity> list) async {
    return _dao.syncUserType(list);
  }
}
