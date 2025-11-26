import 'package:v3_climatica_app/data/db/dao/user_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_entity.dart';

class UserRepository {
  final UserDao _dao;

  UserRepository(this._dao);

  Future<UserEntity?> getById({required int userId}) {
    return _dao.getById(userId);
  }

  Future<void> insert({required UserEntity user}) {
    return _dao.insert(user);
  }

  Future<void> updateMyUserType({
    required int userTypeId,
    required int userId,
  }) {
    return _dao.updateMyUserType(userTypeId, userId);
  }

  Future<void> updateUserOnboardingState(int userId, int userOnboardingState) {
    return _dao.updateUserOnboardingState(userId, userOnboardingState);
  }

  Future<int?> getUserOboardingState(userId) {
    return _dao.getUserOboardingState(userId);
  }
}
