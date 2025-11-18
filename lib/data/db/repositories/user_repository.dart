import 'package:v3_climatica_app/core/enums/user_type_enum.dart';
import 'package:v3_climatica_app/data/db/dao/user_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_entity.dart';

class UserRepository {
  final UserDao _dao;

  UserRepository(this._dao);

  Future<List<UserEntity>> getAll() {
    return _dao.getAll();
  }

  Future<UserEntity?> getById({required int userId}) {
    return _dao.getById(userId);
  }

  Future<void> insert({required UserEntity user}) {
    return _dao.insert(user);
  }

  Future<void> update({required UserEntity user}) {
    return _dao.update(user);
  }

  Future<void> delete({required UserEntity user}) {
    return _dao.clear();
  }

  Future<void> updateMyUserType({
    required UserTypeEnum userType,
    required int userId,
  }) {
    return _dao.updateMyUserType(userType.value, userId);
  }
}
