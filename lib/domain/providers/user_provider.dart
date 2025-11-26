import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/data/api/controllers/user_controller.dart';
import 'package:v3_climatica_app/data/db/entities/user_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/user_crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_pasture_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/user_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';

class UserProvider extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();
  final UserController controller;
  final UserRepository repository;
  final UserCropRepository userCroprepository;
  final UserLivestockRepository userLivestockRepository;
  final UserPastureRepository userPastureRepository;
  bool isLoading = false;

  UserProvider({
    required this.controller,
    required this.repository,
    required this.userCroprepository,
    required this.userLivestockRepository,
    required this.userPastureRepository,
  }) {}

  Future<UserEntity?> getUserById({required int userId}) {
    return repository.getById(userId: userId);
  }

  Future<void> insertUser({required UserEntity user}) async {
    return repository.insert(user: user);
  }

  Future<void> updateUserOnboardingState(userOnboardingState) async {
     final pref = await AuthPreferences.getInstance();
    int userId = pref.getUserId()!;
    return repository.updateUserOnboardingState(userId, userOnboardingState);
  }

  Future<int?> getUserOboardingState() async {
    final pref = await AuthPreferences.getInstance();
    int userId = pref.getUserId()!;
    return repository.getUserOboardingState(userId);
  }

  Future<bool> updateMyUserType({required int userTypeId}) async {
    final authPrefs = await AuthPreferences.getInstance();
    try {
      isLoading = true;
      notifyListeners();

      final userId = authPrefs.getUserId()!;

      //always update
      await repository.updateMyUserType(userTypeId: userTypeId, userId: userId);

      //if has connection internet
      if (await NetworkUtil.hasConnection()) {
        final response = await controller.updateMyUserType(
          userTypeId: userTypeId,
        );

        if (response.data == null) {
          isLoading = false;
          notifyListeners();
          return false;
        }

        if (response.errorCode != null) {
          isLoading = false;
          notifyListeners();
          return false;
        }

        return response.data ?? false;
      }

      return true;
    } catch (e) {
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateUserInterest() async {
    try {
      isLoading = true;
      notifyListeners();

      if (await NetworkUtil.hasConnection()) {
        //get all ids from local db
        List<int> cropIds = await userCroprepository.getAll().then(
          (crops) => crops.map((e) => e.cropId).toList(),
        );
        List<int> livestockIds = await userLivestockRepository.getAll().then(
          (livestocks) => livestocks.map((e) => e.livestockId).toList(),
        );
        List<int> pastureIds = await userPastureRepository.getAll().then(
          (pastures) => pastures.map((e) => e.pastureId).toList(),
        );

        final response = await controller.updateUserInterest(
          cropIds: cropIds,
          livestockIds: livestockIds,
          pastureIds: pastureIds,
        );

        return response.data ?? false;
      }

      return true;
    } catch (e) {
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
