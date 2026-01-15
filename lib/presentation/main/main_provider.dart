import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/app_service_key_enum.dart';
import 'package:v3_climatica_app/core/enums/bottom_navigation_enum.dart';
import 'package:v3_climatica_app/domain/enum/loading_status_enum.dart';
import 'package:v3_climatica_app/domain/models/farm_model.dart';
import 'package:v3_climatica_app/domain/models/farm_weather_model.dart';
import 'package:v3_climatica_app/domain/models/service_model.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';
import 'package:v3_climatica_app/domain/models/user_model.dart';
import 'package:v3_climatica_app/domain/services/crop_service.dart';
import 'package:v3_climatica_app/domain/services/department_service.dart';
import 'package:v3_climatica_app/domain/services/farm_service.dart';
import 'package:v3_climatica_app/domain/services/openweather_service.dart';
import 'package:v3_climatica_app/domain/services/livestock_service.dart';
import 'package:v3_climatica_app/domain/services/measurement_unit_service.dart';
import 'package:v3_climatica_app/domain/services/pasture_service.dart';
import 'package:v3_climatica_app/domain/services/service_service.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/domain/services/land_tenure_service.dart';


class MainProvider extends ChangeNotifier {
  LoadingStatusEnum status = LoadingStatusEnum.idle;
  String userName = "";
  List<dynamic> items = [];

  final userService = locator<UserService>();
  final cropService = locator<CropService>();
  final livestockService = locator<LivestockService>();
  final pastureService = locator<PastureService>();
  final departmentService = locator<DepartmentService>();
  final serviceService = locator<CountryServiceService>();
  final measurementUnitsService = locator<MeasurementUnitService>();
  final landTenuresService = locator<LandTenureService>();

  final farmService = locator<FarmService>();
  final openWeatherService = locator<OpenweatherService>();

  BottomNavigationEnum bottomNavigationSelection = BottomNavigationEnum.home;
  int get currentIndex => bottomNavigationSelection.index;
  FarmModel? selectedFarm; // Currently selected farm ID


  List<CropModel> userCrop = [];
  List<LivestockModel> userLivestock = [];
  List<PastureModel> userPasture = [];
  List<CountryServiceModel> serviceList = [];
  List<FarmModel> farms = [];
  final Map<int, FarmWeatherModel> farmWeatherById = {};

  bool _showSearchButton = false;
  bool _showSearchBar = false;

  bool get showSearchButton => _showSearchButton;

  bool get showSearchBar => _showSearchBar;

  final TextEditingController searchBarController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();
  String searchBarHintText = '';

  Future<void> loadInitialData() async {
    status = LoadingStatusEnum.loading;
    notifyListeners();

    try {
      UserModel userModel = await userService.getUser();
      userName = '${userModel.firstName} ${userModel.lastName}';

      userCrop = await cropService.loadUserCrop(userModel.userId);
      userLivestock = await livestockService.loadUserLivestock(userModel.userId);
      userPasture = await pastureService.loadUserPasture(userModel.userId);
      serviceList = await serviceService.loadCountryService();
      farms = await farmService.loadFarm(userModel.userId);

      if (farms.isNotEmpty && selectedFarm == null) {
        selectedFarm = farms.first;
      } else {
        selectedFarm = null;
      }

      if (hasService(AppServiceKey.forecast)) await loadWeatherForFarms();

      status = LoadingStatusEnum.loaded;
    } catch (_) {
      status = LoadingStatusEnum.error;
    }

    notifyListeners();
  }

  /// Update the bottom navigation selection
  void updateBottomNavigationSelection(BottomNavigationEnum selection) {
    bottomNavigationSelection = selection;

    _showSearchButton = false;
    _showSearchBar = false;
    searchBarController.clear();

    notifyListeners();
  }

  void setShowSearchButton(bool value) {
    if (showSearchButton != value) {
      _showSearchButton = value;
      notifyListeners();
    }
  }

  void setShowSearchBar(bool value) {
    if (showSearchBar != value) {
      _showSearchBar = value;
      if (showSearchBar) {
        searchFocusNode.requestFocus();
      } else {
        searchBarController.clear();
      }
      notifyListeners();
    }
  }

  void setSearchBarHintText(String hintText) {
    if (searchBarHintText != hintText) {
      searchBarHintText = hintText;
      notifyListeners();
    }
  }

  // Load weather data for all farms
  Future<void> loadWeatherForFarms() async {
    if (farms.isEmpty) return;

    farmWeatherById.clear();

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
  }

  // Check if a specific service is available
  bool hasService(AppServiceKey serviceKey) {
    return serviceList.any((service) => service.nameKey == serviceKey.value);
  }

  // Set the selected farm ID
  void setSelectedFarmId(int? farmId) {
    final farmModel = farms.firstWhere((farm) => farm.farmId == farmId);

    if (selectedFarm == farmModel) return;

    selectedFarm = farmModel;
    notifyListeners();
  }

  int _forecastRefreshTick = 0;
  int get forecastRefreshTick => _forecastRefreshTick;

  void triggerForecastRefresh() {
    _forecastRefreshTick++;
    notifyListeners();
  }

  // Convenience getters for specific bottom navigation selections
  bool get isForecastVisible =>
      bottomNavigationSelection == BottomNavigationEnum.forecast;
}
