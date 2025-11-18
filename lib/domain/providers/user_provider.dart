import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/user_type_enum.dart';
import 'package:v3_climatica_app/data/api/controllers/user_controller.dart';
import 'package:v3_climatica_app/data/db/entities/user_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/user_repository.dart';
import 'package:v3_climatica_app/domain/models/user_type_model.dart';
import 'package:v3_climatica_app/shared_preferences.dart';

class UserProvider extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();
  final UserController userController;
  final UserRepository userRepository;

  List<UserTypeModel> userTypes = [];
  bool isLoading = false;

  UserProvider({required this.userController, required this.userRepository}) {}

  Future<UserEntity?> getUserById({required int userId}){
    return userRepository.getById(userId: userId);
  }

  Future<void> insertUser({required UserEntity user}) async {
    return userRepository.insert(user: user);
  }

  Future<bool> updateMyUserType({required UserTypeEnum userType}) async {
    final authPrefs = await AuthPreferences.getInstance();
    try {
      isLoading = true;
      notifyListeners();

      final response = await userController.updateMyUserType(
        userType: userType,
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

      if (response.data == true) {
        final userId = authPrefs.getUserId()!;

        await userRepository.updateMyUserType(userType: userType,
            userId: userId);
      }

      return response.data ?? false;
    } catch (e) {
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
