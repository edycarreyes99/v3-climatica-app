import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/utils/network_helper.dart';
import 'package:v3_climatica_app/data/api/controllers/user_controller.dart';
import 'package:v3_climatica_app/data/db/entities/user_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/user_repository.dart';
import 'package:v3_climatica_app/shared_preferences.dart';

class UserProvider extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();
  final UserController controller;
  final UserRepository repository;
  bool isLoading = false;

  UserProvider({required this.controller, required this.repository}) {}

  Future<UserEntity?> getUserById({required int userId}) {
    return repository.getById(userId: userId);
  }

  Future<void> insertUser({required UserEntity user}) async {
    return repository.insert(user: user);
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
      if (await NetworkHelper.hasConnection()) {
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
}
