import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/enum/loading_status_enum.dart';
import 'package:v3_climatica_app/domain/models/user_model.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/locator.dart';

class UserProvider extends ChangeNotifier {
  LoadingStatusEnum status = LoadingStatusEnum.idle;

  final _userService = locator<UserService>();

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  bool get isReady =>
      status == LoadingStatusEnum.loaded && _currentUser != null;
  bool get isLoggedIn => _currentUser != null;

  int? get userId => _currentUser?.userId;

  String get userName {
    final u = _currentUser;
    if (u == null) return '';
    return '${u.firstName} ${u.lastName}'.trim();
  }

  String get phoneNumber {
    final u = _currentUser;
    if (u == null) return '';
    return u.phoneNumber.trim();
  }

  Future<void> init() async {
    status = LoadingStatusEnum.loading;
    notifyListeners();

    try {
      final u = await _userService.getUser();
      _currentUser = u;
      status = LoadingStatusEnum.loaded;
    } catch (_) {
      _currentUser = null;
      status = LoadingStatusEnum.error;
    }

    notifyListeners();
  }

  Future<void> refresh() async {
    try {
      final u = await _userService.getUser();
      _currentUser = u;
      status = LoadingStatusEnum.loaded;
      notifyListeners();
    } catch (_) {}
  }

  void clear() {
    _currentUser = null;
    status = LoadingStatusEnum.idle;
    notifyListeners();
  }
}
