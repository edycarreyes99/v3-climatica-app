import 'package:v3_climatica_app/data/db/dao/user_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_entity.dart';

class UserRepository {
  final UserDao _dao;

  UserRepository(this._dao);

  Future<UserEntity?> getById(int userId) {
    return _dao.getById(userId);
  }

  Future<void> insert(UserEntity user) {
    return _dao.insert(user);
  }

  Future<int?> getUserOnboardingState(int userId) {
    return _dao.getUserOboardingState(userId);
  }

  Future<void> updateUserInformation(
    int userId,
    int userTypeId,
    int userOnboardingState,
  ) {
    return _dao.updateUserInformation(userTypeId, userOnboardingState, userId);
  }

  Future<void> updateProfile(UserEntity user) {
    return _dao.updateProfile(user);
  }
}
