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

  Future<void> updateModified(int userId, bool modified) {
    return _dao.updateModified(userId, modified);
  }

  Future<void> updateUserType(int userId, int userTypeId) {
    return _dao.updateUserType(userId, userTypeId);
  }

  Future<void> updateUserOnboardingState(int userId, int onboardingState) {
    return _dao.updateUserOnboardingState(userId, onboardingState);
  }

  Future<int?> getUserOnboardingState(int userId) {
    return _dao.getUserOboardingState(userId);
  }
}
