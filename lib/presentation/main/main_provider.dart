import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/app_service_key_enum.dart';
import 'package:v3_climatica_app/domain/enum/loading_status_enum.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/farm_livestock_health_model.dart';
import 'package:v3_climatica_app/domain/models/farm_livestock_productivity_model.dart';
import 'package:v3_climatica_app/domain/models/farm_pasture_performance_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';
import 'package:v3_climatica_app/domain/models/service_model.dart';
import 'package:v3_climatica_app/domain/services/crop_service.dart';
import 'package:v3_climatica_app/domain/services/department_service.dart';
import 'package:v3_climatica_app/domain/services/farm_livestock_health_service.dart';
import 'package:v3_climatica_app/domain/services/farm_livestock_productivity_service.dart';
import 'package:v3_climatica_app/domain/services/farm_pasture_performance_service.dart';
import 'package:v3_climatica_app/domain/services/livestock_service.dart';
import 'package:v3_climatica_app/domain/services/pasture_service.dart';
import 'package:v3_climatica_app/domain/services/service_service.dart';
import 'package:v3_climatica_app/locator.dart';

class MainProvider extends ChangeNotifier {
  LoadingStatusEnum status = LoadingStatusEnum.idle;

  final cropService = locator<CropService>();
  final livestockService = locator<LivestockService>();
  final pastureService = locator<PastureService>();
  final departmentService = locator<DepartmentService>();
  final serviceService = locator<CountryServiceService>();

  final farmLivestockProductivityService =
      locator<FarmLivestockProductivityService>();
  final farmPasturePerformanceService =
      locator<FarmPasturePerformanceService>();
  final farmLivestockHealthService = locator<FarmLivestockHealthService>();

  List<CropModel> userCrop = [];
  List<LivestockModel> userLivestock = [];
  List<PastureModel> userPasture = [];
  List<CountryServiceModel> serviceList = [];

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

      farmLivestockProductivity = await farmLivestockProductivityService
          .loadLivestockProductivity();

      farmPasturePerformances = await farmPasturePerformanceService
          .loadFarmPasturePerformance();

      farmLivestockHealths = await farmLivestockHealthService
          .loadFarmLivestockHealths();

      status = LoadingStatusEnum.loaded;
    } catch (_) {
      status = LoadingStatusEnum.error;
    }

    notifyListeners();
  }

  bool hasService(AppServiceKey serviceKey) {
    return serviceList.any((s) => s.nameKey == serviceKey.value);
  }

  void reset() {
    status = LoadingStatusEnum.idle;
    userCrop = [];
    userLivestock = [];
    userPasture = [];
    serviceList = [];
    farmLivestockProductivity = [];
    farmPasturePerformances = [];
    farmLivestockHealths = [];
    notifyListeners();
  }
}
