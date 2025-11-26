import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/user_onboarding_enum.dart';
import 'package:v3_climatica_app/core/enums/user_type_enum.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/enum/sync_error_enum.dart';
import 'package:v3_climatica_app/domain/enum/sync_status_enum.dart';
import 'package:v3_climatica_app/domain/providers/crop_provider.dart';
import 'package:v3_climatica_app/domain/providers/livestock_provider.dart';
import 'package:v3_climatica_app/domain/providers/onboarding_provider.dart';
import 'package:v3_climatica_app/domain/providers/pasture_provider.dart';
import 'package:v3_climatica_app/domain/providers/user_crop_provider.dart';
import 'package:v3_climatica_app/domain/providers/user_livestock_provider.dart';
import 'package:v3_climatica_app/domain/providers/user_pasture_provider.dart';
import 'package:v3_climatica_app/domain/providers/user_provider.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/domain/providers/country_provider.dart';
import 'package:v3_climatica_app/domain/providers/user_type_provider.dart';

class SyncProvider extends ChangeNotifier {
  SyncStatusEnum _status = SyncStatusEnum.idle;
  SyncStatusEnum get status => _status;

  bool _isSyncing = false;
  bool get isSyncing => _isSyncing;

  SyncProvider();

  /// Synchronizes base catalogs
  Future<SyncErrorEnum> syncInitialCatalogs() async {
    if (_isSyncing) return SyncErrorEnum.none;
    _isSyncing = true;
    notifyListeners();

    try {
      // Check for internet connection
      _setStatus(SyncStatusEnum.checkingConnection);

      final hasNet = await NetworkUtil.hasConnection();

      if (!hasNet) {
        _setStatus(SyncStatusEnum.noInternet);
        return SyncErrorEnum.noInternet;
      }

      // Prepare synchronization
      _setStatus(SyncStatusEnum.preparingSync);

      // Execute synchronization tasks
      final tasks = <Future<void> Function()>[_syncCountries];

      for (final task in tasks) {
        await task();
      }
      _setStatus(SyncStatusEnum.success);

      return SyncErrorEnum.none;
    } catch (_) {
      _setStatus(SyncStatusEnum.errorServer);
      return SyncErrorEnum.serverError;
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<SyncErrorEnum> syncCatalogs() async {
    if (_isSyncing) return SyncErrorEnum.none;
    _isSyncing = true;
    notifyListeners();

    try {
      // Check for internet connection
      _setStatus(SyncStatusEnum.checkingConnection);

      final hasNet = await NetworkUtil.hasConnection();

      if (!hasNet) {
        _setStatus(SyncStatusEnum.noInternet);
        return SyncErrorEnum.noInternet;
      }

      // Prepare synchronization
      _setStatus(SyncStatusEnum.preparingSync);

      // Execute synchronization tasks
      final tasks = <Future<void> Function()>[
        _syncOnboarding,
        _syncOnboarding,
        _syncUserTypes,
        _syncCrop,
        _syncLivestock,
        _syncPasture,
        _syncUserCrop,
        _syncUserLivestock,
        _syncUserPasture,
        _validateUserOboardingState,
      ];

      for (final task in tasks) {
        await task();
      }
      _setStatus(SyncStatusEnum.success);

      return SyncErrorEnum.none;
    } catch (_) {
      _setStatus(SyncStatusEnum.errorServer);
      return SyncErrorEnum.serverError;
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  /// Synchronize countries catalog
  Future<void> _syncCountries() async {
    _setStatus(SyncStatusEnum.syncingCountries);

    final countryProvider = locator<CountryProvider>();
    try {
      await countryProvider.syncCountries();
    } catch (_) {
      _setStatus(SyncStatusEnum.errorServer);
      rethrow;
    }
  }

  Future<void> _syncOnboarding() async {
    _setStatus(SyncStatusEnum.syncingOnboarding);

    final onboardingProvider = locator<OnboardingProvider>();
    try {
      await onboardingProvider.syncOnboarding();
    } catch (_) {
      _setStatus(SyncStatusEnum.errorServer);
      rethrow;
    }
  }

  Future<void> _syncUserTypes() async {
    _setStatus(SyncStatusEnum.syncingUserTypes);
    final userTypesProvider = locator<UserTypeProvider>();

    try {
      await userTypesProvider.syncUserTypes();
    } catch (_) {
      _setStatus(SyncStatusEnum.errorServer);
    }
  }

  Future<void> _syncUserCrop() async {
    _setStatus(SyncStatusEnum.syncingUserTypes);
    final provider = locator<UserCropProvider>();

    try {
      await provider.syncUserCrops();
    } catch (_) {
      _setStatus(SyncStatusEnum.errorServer);
    }
  }

  Future<void> _syncUserLivestock() async {
    _setStatus(SyncStatusEnum.syncingUserTypes);
    final provider = locator<UserLivestockProvider>();

    try {
      await provider.syncUserLivestocks();
    } catch (_) {
      _setStatus(SyncStatusEnum.errorServer);
    }
  }

  Future<void> _syncUserPasture() async {
    _setStatus(SyncStatusEnum.syncingUserTypes);
    final provider = locator<UserPastureProvider>();

    try {
      await provider.syncUserPastures();
    } catch (_) {
      _setStatus(SyncStatusEnum.errorServer);
    }
  }

  /// Displays validating session status
  void showValidatingSession() {
    _setStatus(SyncStatusEnum.validatingSession);
  }

  void _setStatus(SyncStatusEnum newStatus) {
    _status = newStatus;
    notifyListeners();
  }

  Future<void> _syncCrop() async {
    _setStatus(SyncStatusEnum.syncingCrop);

    final provider = locator<CropProvider>();
    try {
      await provider.syncCrops();
    } catch (_) {
      _setStatus(SyncStatusEnum.errorServer);
      rethrow;
    }
  }

  Future<void> _syncLivestock() async {
    _setStatus(SyncStatusEnum.syncingPasture);

    final provider = locator<LivestockProvider>();
    try {
      await provider.syncLivestock();
    } catch (_) {
      _setStatus(SyncStatusEnum.errorServer);
      rethrow;
    }
  }

  Future<void> _syncPasture() async {
    _setStatus(SyncStatusEnum.syncingPasture);

    final provider = locator<PastureProvider>();
    try {
      await provider.syncPasture();
    } catch (_) {
      _setStatus(SyncStatusEnum.errorServer);
      rethrow;
    }
  }

  Future<void> _validateUserOboardingState() async {
    _setStatus(SyncStatusEnum.validatingInterest);

    final userProvider = locator<UserProvider>();
    final cropProvider = locator<UserCropProvider>();
    final livestockProvider = locator<UserLivestockProvider>();
    final pastureProvider = locator<UserPastureProvider>();
    final prefs = await AuthPreferences.getInstance();

    try {
      final user = await userProvider.getUserById(userId: prefs.getUserId()!);

      if (user?.userTypeId == UserTypeEnum.unassigned.value) {
        userProvider.updateUserOnboardingState(
          UserOnboardingStepEnum.chooseUserType.value,
        );
      } else {
        await cropProvider.loadUserCrops();
        await livestockProvider.loadUserLivestocks();
        await pastureProvider.loadUserPastures();

        if (cropProvider.userCrop.isEmpty &&
            livestockProvider.userLivestock.isEmpty &&
            pastureProvider.userPasture.isEmpty) {
          userProvider.updateUserOnboardingState(
            UserOnboardingStepEnum.interest.value,
          );
        } else {
          userProvider.updateUserOnboardingState(
            UserOnboardingStepEnum.completed.value,
          );
        }
      }
    } catch (_) {
      _setStatus(SyncStatusEnum.errorServer);
      rethrow;
    }
  }
}
