import 'package:flutter/cupertino.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/user_model.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/locator.dart';

class ProfileProvider extends ChangeNotifier{
  final UserService _userService = locator<UserService>();
  UserModel? currentUser;
  final prefs = locator<AuthPreferences>();
  String phoneNumber = '';

  Future<void> loadInitialData(BuildContext context) async {
    phoneNumber = prefs.getPhoneNumber() ?? '';
    currentUser = await _userService.getUser();
    notifyListeners();
  }
}