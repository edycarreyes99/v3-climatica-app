import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/api/controllers/user_type_controller.dart';
import 'package:v3_climatica_app/data/db/entities/user_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/user_repository.dart';

class UserProvider extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();
  final UserTypeController userController;
  final UserRepository userRepository;
  bool isLoading = false;

  UserProvider({
    required this.userController,
    required this.userRepository
  }) {}

  Future<UserEntity?> getUserById({required int userId}) {
    return userRepository.getById(userId: userId);
  }

  Future<void> insertUser({required UserEntity user}) async {
    return userRepository.insert(user: user);
  }
}
