import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/user_onboarding_state_enum.dart';
import 'package:v3_climatica_app/domain/services/sync_service.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';

/// Sync stages enum
enum SyncStage {
  idle,
  checkingNetwork,
  syncingCountries,
  syncingCatalogs,
  syncingUserInformation,
  completed,
  error,
}

class SyncProvider extends ChangeNotifier {
  SyncStage stage = SyncStage.idle;
  final userService = locator<UserService>();
  int userOnboardingState = UserOnboardingStateEnum.resgister.value;

  /// Sets current sync stage.
  void _setStage(SyncStage newStage) {
    stage = newStage;
  }

  /// Performs initial catalog sync (only minimal data).
  Future<bool> syncInitialCatalogs() async {
    _setStage(SyncStage.checkingNetwork);

    final hasNet = await NetworkUtil.hasConnection();
    if (!hasNet) {
      _setStage(SyncStage.error);
      return false;
    }

    userOnboardingState =
        await userService.getUserOnboardingState() ??
        UserOnboardingStateEnum.resgister.value;

    try {
      // Country
      _setStage(SyncStage.syncingCountries);
      await locator<SyncService>().syncInitCatalogs();

      // Catalog
      _setStage(SyncStage.syncingCatalogs);
      await locator<SyncService>().syncCatalogs();

      // User Information
      _setStage(SyncStage.syncingUserInformation);
      await locator<SyncService>().syncUserInformation();

      _setStage(SyncStage.completed);
      return true;
    } catch (_) {
      _setStage(SyncStage.error);
      return false;
    }
  }
}
