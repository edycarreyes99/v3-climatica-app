import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/user_onboarding_state_enum.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/enum/sync_error_enum.dart';
import 'package:v3_climatica_app/domain/enum/sync_status_enum.dart';
import 'package:v3_climatica_app/domain/services/sync_service.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/locator.dart';

class SplashProvider extends ChangeNotifier {
  final syncService = locator<SyncService>();
  final userService = locator<UserService>();

  SyncStatusEnum status = SyncStatusEnum.idle;
  SyncErrorEnum? error;

  int userOnboardingState = UserOnboardingStateEnum.resgister.value;
  bool isSessionValid = false;
  bool isGlobalApp = false;
  bool omitOnboarding = true;

  Future<void> init() async {
    final prefs = await AuthPreferences.getInstance();
    isGlobalApp = prefs.getIsGlobalAPP();

    _updateStatus(SyncStatusEnum.checkingConnection);

    if (prefs.isSessionValid()) {
      isSessionValid = true;
      _updateStatus(SyncStatusEnum.validatingSession);

      userOnboardingState = await userService.getUserOnboardingState() ?? UserOnboardingStateEnum.resgister.value;

      _updateStatus(SyncStatusEnum.success);
      return;
    }

    bool noInternet = await NetworkUtil.hasConnection();

    if (!noInternet) {
      _updateStatus(SyncStatusEnum.noInternet);
      return;
    }

    await _syncInitialCatalogs();
  }

  Future<void> _syncInitialCatalogs() async {
    _updateStatus(SyncStatusEnum.preparingSync);

    try {
      _updateStatus(SyncStatusEnum.syncingCountries);
      final result = await syncService.syncInitCatalogs();

      if (!result) {
        _updateStatus(SyncStatusEnum.errorServer);
        return;
      }

      _updateStatus(SyncStatusEnum.success);
    } catch (_) {
      error = SyncErrorEnum.serverError;
      _updateStatus(SyncStatusEnum.errorServer);
    }
  }

  void _updateStatus(SyncStatusEnum newStatus) {
    status = newStatus;
    notifyListeners();
  }
}
