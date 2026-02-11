import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/app_service_key_enum.dart';
import 'package:v3_climatica_app/core/enums/bottom_navigation_enum.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/enum/loading_status_enum.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/farm_livestock_health_model.dart';
import 'package:v3_climatica_app/domain/models/farm_livestock_productivity_model.dart';
import 'package:v3_climatica_app/domain/models/farm_model.dart';
import 'package:v3_climatica_app/domain/models/farm_pasture_performance_model.dart';
import 'package:v3_climatica_app/domain/models/farm_weather_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';
import 'package:v3_climatica_app/domain/models/service_model.dart';
import 'package:v3_climatica_app/domain/services/crop_service.dart';
import 'package:v3_climatica_app/domain/services/department_service.dart';
import 'package:v3_climatica_app/domain/services/farm_livestock_health_service.dart';
import 'package:v3_climatica_app/domain/services/farm_livestock_productivity_service.dart';
import 'package:v3_climatica_app/domain/services/farm_pasture_performance_service.dart';
import 'package:v3_climatica_app/domain/services/farm_service.dart';
import 'package:v3_climatica_app/domain/services/livestock_service.dart';
import 'package:v3_climatica_app/domain/services/openweather_service.dart';
import 'package:v3_climatica_app/domain/services/pasture_service.dart';
import 'package:v3_climatica_app/domain/services/service_service.dart';
import 'package:v3_climatica_app/locator.dart';

class MainProvider extends ChangeNotifier {
  LoadingStatusEnum status = LoadingStatusEnum.idle;
  final authPreferences = locator<AuthPreferences>();
  final cropService = locator<CropService>();
  final livestockService = locator<LivestockService>();
  final pastureService = locator<PastureService>();
  final departmentService = locator<DepartmentService>();
  final serviceService = locator<CountryServiceService>();
  final farmService = locator<FarmService>();
  final openWeatherService = locator<OpenweatherService>();
  final farmLivestockProductivityService = locator<FarmLivestockProductivityService>();
  final farmPasturePerformanceService = locator<FarmPasturePerformanceService>();
  final farmLivestockHealthService = locator<FarmLivestockHealthService>();

  BottomNavigationEnum bottomNavigationSelection = BottomNavigationEnum.home;

  int get currentIndex => bottomNavigationSelection.index;

  FarmModel? selectedFarm;
  List<CropModel> userCrop = [];
  List<LivestockModel> userLivestock = [];
  List<PastureModel> userPasture = [];
  List<CountryServiceModel> serviceList = [];
  List<FarmModel> farms = [];
  final Map<int, FarmWeatherModel> farmWeatherById = {};

  List<FarmLivestockProductivityModel> farmLivestockProductivity = [];
  List<FarmPasturePerformanceModel> farmPasturePerformances = [];
  List<FarmLivestockHealthModel> farmLivestockHealths = [];

  Future<void> loadInitialData({required int userId}) async {
    status = LoadingStatusEnum.loading;
    notifyListeners();

    try {
      userCrop = await cropService.loadUserCrop(userId);
      userLivestock = await livestockService.loadUserLivestock(userId);
      userPasture = await pastureService.loadUserPasture(userId);
      serviceList = await serviceService.loadCountryService();
      farms = await farmService.loadFarm(userId);
      farmLivestockProductivity = await farmLivestockProductivityService
          .loadLivestockProductivity();
      farmPasturePerformances = await farmPasturePerformanceService.loadFarmPasturePerformance();
      farmLivestockHealths = await farmLivestockHealthService.loadFarmLivestockHealths();
      print('Farm livestock healths: $farmLivestockHealths');

      selectedFarm = farms.isNotEmpty ? farms.first : null;

      if (hasService(AppServiceKey.forecast)) {
        await loadWeatherForFarms();
      }

      status = LoadingStatusEnum.loaded;
    } catch (error) {
      status = LoadingStatusEnum.error;
    }

    notifyListeners();
  }

  void reset() {
    status = LoadingStatusEnum.idle;
    userCrop = [];
    userLivestock = [];
    userPasture = [];
    serviceList = [];
    farms = [];
    selectedFarm = null;
    farmWeatherById.clear();
    notifyListeners();
  }

  void updateBottomNavigationSelection(BottomNavigationEnum selection) {
    bottomNavigationSelection = selection;
    notifyListeners();
  }

  Future<void> loadWeatherForFarms() async {
    if (farms.isEmpty) return;

    farmWeatherById.clear();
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
    } catch (_) {}
  }

  bool hasService(AppServiceKey serviceKey) {
    return serviceList.any((service) => service.nameKey == serviceKey.value);
  }

  void setSelectedFarmId(int? farmId) {
    if (farmId == null) return;

    final farmModel = farms.firstWhere((farm) => farm.farmId == farmId);
    if (selectedFarm == farmModel) return;

    selectedFarm = farmModel;
    notifyListeners();
  }

  bool get isForecastVisible =>
      bottomNavigationSelection == BottomNavigationEnum.forecast;

  Future<void> reloadFarms() async {
    try {
      final userId = authPreferences.getUserId();
      if (userId == null) return;

      farms = await farmService.loadFarm(userId);
      selectedFarm = farms.isNotEmpty ? farms.first : null;
      notifyListeners();
    } catch (_) {}
  }
}
