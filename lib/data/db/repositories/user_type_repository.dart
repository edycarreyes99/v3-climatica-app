import 'package:v3_climatica_app/core/enums/user_type_enum.dart';
import 'package:v3_climatica_app/data/db/dao/user_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_type_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_type_entity.dart';

class UserTypeRepository {
  final UserTypeDao _dao;

  UserTypeRepository(this._dao);

  Future<List<UserTypeEntity>> getAll() {
    final data = _dao.getAll();
    return data;
  }

  Future<void> updateMyUserType({
    required UserTypeEnum userType,
    required int userId,
  }) {
    return _dao.updateMyUserType(userType.value, userId);
  }

  Future<void> syncUserTypes(List<UserTypeEntity> userTypesList) {
    return _dao.syncUserTypes(userTypesList);
  }
}