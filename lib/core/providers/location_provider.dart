import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/location_selector_model.dart';
import 'package:v3_climatica_app/domain/services/location_service.dart';
import 'package:v3_climatica_app/locator.dart';

class LocationProvider extends ChangeNotifier {
  final authPreferences = locator<AuthPreferences>();
  final locationService = locator<LocationService>();

  List<LocationSelectorModel> locations = [];

  bool _loading = false;
  bool get isLoading => _loading;

  Future<void> loadLocations({required int userId}) async {
    _loading = true;
    notifyListeners();

    try {
      locations = await locationService.loadSelectorLocations(userId);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> reloadLocations() async {
    final userId = authPreferences.getUserId();
    if (userId == null) return;
    await loadLocations(userId: userId);
  }

  void reset() {
    locations = [];
    _loading = false;
    notifyListeners();
  }
}
