import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/models/user_model.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum ProfileState { idle, loading, loaded, error }

class ProfileProvider extends ChangeNotifier {
  final UserService _userService = locator<UserService>();

  ProfileState _status = ProfileState.idle;

  ProfileState get status => _status;

  UserModel? currentUser;
  String phoneNumber = '';

  Future<void> loadInitialData() async {
    if (_status == ProfileState.loading) return;

    _status = ProfileState.loading;
    notifyListeners();

    try {
       
      currentUser = await _userService.getUser();
      _status = ProfileState.loaded;
    } catch (e) {
      _status = ProfileState.error;
    } finally {
      notifyListeners();
    }
  }
}
