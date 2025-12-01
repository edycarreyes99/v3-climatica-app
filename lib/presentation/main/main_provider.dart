import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/enum/loading_status_enum.dart';
import 'package:v3_climatica_app/domain/models/service_model.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/department_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';
import 'package:v3_climatica_app/domain/models/user_model.dart';
import 'package:v3_climatica_app/domain/services/crop_service.dart';
import 'package:v3_climatica_app/domain/services/department_service.dart';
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

  List<CropModel> userCrop = [];
  List<LivestockModel> userLivestock = [];
  List<PastureModel> userPasture = [];
  List<CountryServiceModel> serviceList = [];
  List<DepartmentModel> departments = [];

  Future<void> loadInitialData() async {
    status = LoadingStatusEnum.loading;
    notifyListeners();

    try {
      UserModel userModel = await userService.getUser();
      userName = userModel.name;

      userCrop = await cropService.loadUserCrop(userModel.userId);
      userLivestock = await livestockService.loadUserLivestock(
        userModel.userId,
      );
      userPasture = await pastureService.loadUserPasture(userModel.userId);
      serviceList = await serviceService.loadCountryService();

      departments = await departmentService.loadDepartments();

      status = LoadingStatusEnum.loaded;
    } catch (_) {
      status = LoadingStatusEnum.error;
    }

    notifyListeners();
  }
}
