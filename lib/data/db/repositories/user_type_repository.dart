import 'package:v3_climatica_app/core/enums/user_type_enum.dart';
import 'package:v3_climatica_app/data/db/dao/user_dao.dart';

class UserTypeRepository {
  final UserDao _dao;

  UserTypeRepository(this._dao);

  Future<void> updateMyUserType({
    required UserTypeEnum userType,
    required int userId,
  }) {
    return _dao.updateMyUserType(userType.value, userId);
  }
}