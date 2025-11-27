import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/data/api/controllers/user_controller.dart';
import 'package:v3_climatica_app/data/db/entities/user_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/user_crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_pasture_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';

class UserService {
  final UserRepository userRepository;
  final UserController userController;
  final UserCropRepository userCropRepository;
  final UserLivestockRepository userLivestockRepository;
  final UserPastureRepository userPastureRepository;
  final AuthPreferences authPreferences;

  UserService({
    required this.userRepository,
    required this.userController,
    required this.userCropRepository,
    required this.userLivestockRepository,
    required this.userPastureRepository,
    required this.authPreferences,
  });

  /// Inserts a new user into the local database.
  Future<void> insertUser(UserEntity user) {
    return userRepository.insert(user);
  }

  /// Updates the onboarding state of the authenticated user.
  Future<bool> updateUserOnboardingState(int state) async {
    final userId = authPreferences.getUserId();
    if (userId == null) return false;

    await userRepository.updateUserOnboardingState(userId, state);
    return true;
  }

  /// Retrieves the onboarding state of the authenticated user.
  Future<int?> getUserOnboardingState() async {
    final userId = authPreferences.getUserId();
    if (userId == null) return null;

    return await userRepository.getUserOnboardingState(userId);
  }

  /// Updates the user type (role or category).
  Future<bool> updateUserType(int userTypeId) async {
    final userId = authPreferences.getUserId();
    if (userId == null) return false;

    await userRepository.updateUserType(userId, userTypeId);
    return true;
  }

  /// Syncs modified user information to the server.
  /// If success, marks the user as not modified locally.
  Future<bool> updateUserInformation() async {
    final userId = authPreferences.getUserId();
    if (userId == null) return false;

    final user = await userRepository.getById(userId);
    if (user == null) return false;

    // Only sync if user is marked as modified
    if (user.modified && await NetworkUtil.hasConnection()) {
      final response = await userController.updateUserInformation(
        userTypeId: user.userStateId,
        userOnboardingState: user.userOnboardingState,
      );

      if (response.data == null) return false;
      if (response.errorCode != null) return false;

      if (response.data!) {
        await userRepository.updateModified(userId, false);
        return true;
      } else {
        return false;
      }
    }

    return true;
  }

  /// Sends all user interest selections (crops, livestock, pasture) to the API.
  Future<bool> updateUserInterest() async {
    if (!await NetworkUtil.hasConnection()) {
      return true;
    }

    // Load selections from local DB
    final cropIds = await userCropRepository.getAll().then(
      (list) => list.map((e) => e.cropId).toList(),
    );

    final livestockIds = await userLivestockRepository.getAll().then(
      (list) => list.map((e) => e.livestockId).toList(),
    );

    final pastureIds = await userPastureRepository.getAll().then(
      (list) => list.map((e) => e.pastureId).toList(),
    );

    final response = await userController.updateUserInterest(
      cropIds: cropIds,
      livestockIds: livestockIds,
      pastureIds: pastureIds,
    );

    return response.data ?? false;
  }
}
