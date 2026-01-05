import 'package:flutter/material.dart';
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
import 'package:v3_climatica_app/domain/services/farm_weather_service.dart';
import 'package:v3_climatica_app/domain/services/livestock_service.dart';
import 'package:v3_climatica_app/domain/services/pasture_service.dart';
import 'package:v3_climatica_app/domain/services/service_service.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/locator.dart';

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
  final farmService = locator<FarmService>();
  final farmWeatherService = locator<FarmWeatherService>();

  BottomNavigationEnum bottomNavigationSelection = BottomNavigationEnum.home;

  List<CropModel> userCrop = [];
  List<LivestockModel> userLivestock = [];
  List<PastureModel> userPasture = [];
  List<CountryServiceModel> serviceList = [];
  List<FarmModel> farms = [];
  final Map<int, FarmWeatherModel> farmWeatherById = {};

  Future<void> loadInitialData() async {
    status = LoadingStatusEnum.loading;
    notifyListeners();

    try {
      UserModel userModel = await userService.getUser();
      userName = '${userModel.firstName} ${userModel.lastName}';

      userCrop = await cropService.loadUserCrop(userModel.userId);
      userLivestock = await livestockService.loadUserLivestock(
        userModel.userId,
      );
      userPasture = await pastureService.loadUserPasture(userModel.userId);
      serviceList = await serviceService.loadCountryService();
      farms = await farmService.loadFarm(userModel.userId);
      await loadWeatherForFarms();

      status = LoadingStatusEnum.loaded;
    } catch (_) {
      status = LoadingStatusEnum.error;
    }

    notifyListeners();
  }

  void updateBottomNavigationSelection(BottomNavigationEnum selection) {
    bottomNavigationSelection = selection;
    notifyListeners();
  }

  Future<void> loadWeatherForFarms() async {
    if (farms.isEmpty) return;

    farmWeatherById.clear();

    final results = await Future.wait(
      farms.map((f) async {
        try {
          final w = await farmWeatherService.weather(f.farmId);
          return FarmWeatherModel(
            farmId: f.farmId,
            temperature: w.temperature,
            description: w.description,
            icon: w.icon,
            //region: w.region,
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
}
