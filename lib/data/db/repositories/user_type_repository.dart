import 'package:v3_climatica_app/data/db/dao/user_type_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_type_entity.dart';

class UserTypeRepository {
  final UserTypeDao _dao;

  UserTypeRepository(this._dao);

  Future<List<UserTypeEntity>> getAll() {
    final data = _dao.getAll();
    return data;
  }

  Future<void> syncUserType(List<UserTypeEntity> userTypesList) {
    return _dao.syncUserType(userTypesList);
  }
}