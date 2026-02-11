import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/farm_model.dart';
import 'package:v3_climatica_app/domain/services/farm_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum FarmSelectorStatus { idle, loading, loaded, error }

class FarmSelectorProvider extends ChangeNotifier {
  final FarmService farmService = locator<FarmService>();
  final AuthPreferences authPreferences = locator<AuthPreferences>();

  FarmSelectorStatus _status = FarmSelectorStatus.idle;
  FarmSelectorStatus get status => _status;

  bool get isLoading => _status == FarmSelectorStatus.loading;

  List<FarmModel> farms = [];

  Future<void> loadFarms() async {
    _status = FarmSelectorStatus.loading;
    notifyListeners();

    try {
      final userId = authPreferences.getUserId();
      if (userId == null) {
        farms = [];
        _status = FarmSelectorStatus.loaded;
        notifyListeners();
        return;
      }

      farms = await farmService.loadFarm(userId);

      _status = FarmSelectorStatus.loaded;
    } catch (_) {
      _status = FarmSelectorStatus.error;
    }

    notifyListeners();
  }
}
