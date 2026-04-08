import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/farm_model.dart';
import 'package:v3_climatica_app/domain/models/farm_weather_model.dart';
import 'package:v3_climatica_app/domain/models/farm_selector_model.dart';
import 'package:v3_climatica_app/domain/models/location_selector_model.dart';
import 'package:v3_climatica_app/domain/services/farm_service.dart';
import 'package:v3_climatica_app/domain/services/location_service.dart';
import 'package:v3_climatica_app/domain/services/openweather_service.dart';
import 'package:v3_climatica_app/locator.dart';

class FarmProvider extends ChangeNotifier {
  final authPreferences = locator<AuthPreferences>();
  final farmService = locator<FarmService>();
  final locationService = locator<LocationService>();
  final openWeatherService = locator<OpenweatherService>();

  List<FarmModel> farms = [];
  List<FarmSelectorModel> selectorFarms = [];
  List<LocationSelectorModel> selectorLocations = [];
  FarmModel? selectedFarm;

  final Map<int, FarmWeatherModel> farmWeatherById = {};

  bool _loading = false;
  bool get isLoading => _loading;

  Future<void> loadFarms({required int userId}) async {
    _loading = true;
    notifyListeners();

    try {
      final results = await Future.wait([
        farmService.loadFarm(userId),
        farmService.loadSelectorFarms(userId),
      ]);

      farms = results[0] as List<FarmModel>;
      selectorFarms = results[1] as List<FarmSelectorModel>;

      selectedFarm = farms.isNotEmpty ? farms.first : null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> loadLocations({required int userId}) async {
    _loading = true;
    notifyListeners();

    try {
      selectorLocations = await locationService.loadSelectorLocations(userId);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void setSelectedFarmId(int? farmId) {
    if (farmId == null) return;
    if (farms.isEmpty) return;

    final farmModel = farms.firstWhereOrNull((f) => f.farmId == farmId);
    if (farmModel == null) return;
    if (selectedFarm?.farmId == farmModel.farmId) return;

    selectedFarm = farmModel;

    notifyListeners();
  }

  Future<void> reloadFarms() async {
    final userId = authPreferences.getUserId();
    if (userId == null) return;
    await loadFarms(userId: userId);
  }

  Future<void> reloadLocations() async {
    final userId = authPreferences.getUserId();
    if (userId == null) return;
    await loadLocations(userId: userId);
  }

  Future<void> loadWeatherForFarms() async {
    if (farms.isEmpty) return;

    farmWeatherById.clear();
    notifyListeners();

    try {
      final results = await Future.wait(
        farms.map((f) async {
          try {
            final w = await openWeatherService.getFarmWeather(f.farmId);
            return FarmWeatherModel(
              farmId: f.farmId,
              temperature: w.temperature,
              icon: w.icon,
              departmentName: w.departmentName,
            );
          } catch (_) {
            return null;
          }
        }),
      );

      for (final w in results) {
        if (w != null) {
          farmWeatherById[w.farmId] = w;
        }
      }
    } finally {
      notifyListeners();
    }
  }

  void reset() {
    farms = [];
    selectorFarms = [];
    selectorLocations = [];
    selectedFarm = null;
    farmWeatherById.clear();
    _loading = false;
    notifyListeners();
  }
}
