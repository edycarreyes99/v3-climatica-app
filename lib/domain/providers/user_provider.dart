import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/db/entities/user_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/user_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';

class UserProvider extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();
  final UserRepository userRepository;

  bool isLoading = false;

  UserProvider({required this.userRepository});

  Future<void> insertUser({required UserEntity user}) async {
    return userRepository.insert(user: user);
  }

  Future<bool> updateUserOnboardingState(int userOnboardingState) async {
    try {
      final pref = await AuthPreferences.getInstance();
      int userId = pref.getUserId()!;
      await userRepository.updateUserOnboardingState(
        userId,
        userOnboardingState,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<int?> getUserOboardingState() async {

    return await userRepository.getUserOboardingState();
  }

  Future<bool> updateUserType(int userTypeId) async {
    try {
      await userRepository.updateUserType(userTypeId);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> syncUserInformation() async {
    try {
      isLoading = true;
      notifyListeners();

      return await userRepository.syncUserInformation();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateUserInterest() async {
    try {
      isLoading = true;
      notifyListeners();

      return await userRepository.updateUserInterest();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
