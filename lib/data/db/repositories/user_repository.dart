import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/data/api/controllers/user_controller.dart';
import 'package:v3_climatica_app/data/db/dao/user_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/user_crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_pasture_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';

class UserRepository {
  final UserDao _dao;
  final UserController _controller;
  final UserCropRepository _userCropRepository;
  final UserLivestockRepository _userLivestockRepository;
  final UserPastureRepository _userPastureRepository;
  final AuthPreferences _authPreferences;

  UserRepository(
    this._dao,
    this._controller,
    this._userCropRepository,
    this._userLivestockRepository,
    this._userPastureRepository,
    this._authPreferences,
  );

  Future<UserEntity?> getById(int userId) {
    return _dao.getById(userId);
  }

  Future<void> insert({required UserEntity user}) {
    return _dao.insert(user);
  }

  Future<void> updateModified(bool modified) async {
    final pref = await AuthPreferences.getInstance();
    int userId = pref.getUserId()!;
    return _dao.updateModified(userId, modified);
  }

  Future<void> updateUserType(int userTypeId) async {
    final pref = await AuthPreferences.getInstance();
    int userId = pref.getUserId()!;
    return _dao.updateUserType(userId, userTypeId);
  }

  Future<void> updateUserOnboardingState(int userId, int userOnboardingState) {
    return _dao.updateUserOnboardingState(userId, userOnboardingState);
  }

  Future<int?> getUserOboardingState() async {
    final pref = await AuthPreferences.getInstance();
    int userId = pref.getUserId()!;
    return _dao.getUserOboardingState(userId);
  }

  Future<bool> syncUserInformation() async {
    final userId = _authPreferences.getUserId()!;
    final user = await getById(userId);

    if (user == null) return false;

    if (user.modified && await NetworkUtil.hasConnection()) {
      final response = await _controller.updateUserInformation(
        userTypeId: user.userStateId,
        userOnboardingState: user.userOnboardingState,
      );

      if (response.data == null) return false;
      if (response.errorCode != null) return false;

      if (response.data!) {
        await updateModified(false);
      } else {
        return false;
      }
    }

    return true;
  }

  Future<bool> updateUserInterest() async {
    if (!await NetworkUtil.hasConnection()) {
      return true;
    }

    final cropIds = await _userCropRepository.getAll().then(
      (crops) => crops.map((e) => e.cropId).toList(),
    );

    final livestockIds = await _userLivestockRepository.getAll().then(
      (l) => l.map((e) => e.livestockId).toList(),
    );

    final pastureIds = await _userPastureRepository.getAll().then(
      (p) => p.map((e) => e.pastureId).toList(),
    );

    final response = await _controller.updateUserInterest(
      cropIds: cropIds,
      livestockIds: livestockIds,
      pastureIds: pastureIds,
    );

    return response.data ?? false;
  }
}
