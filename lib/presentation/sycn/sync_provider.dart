import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/services/sync_service.dart';
import 'package:v3_climatica_app/locator.dart';

// Domain services
import 'package:v3_climatica_app/domain/services/country_service.dart';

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
