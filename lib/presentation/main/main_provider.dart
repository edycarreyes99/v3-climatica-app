import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/enum/loading_status_enum.dart';
import 'package:v3_climatica_app/domain/models/service_model.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';
import 'package:v3_climatica_app/domain/models/user_model.dart';
import 'package:v3_climatica_app/domain/services/crop_service.dart';
import 'package:v3_climatica_app/domain/services/livestock_service.dart';
import 'package:v3_climatica_app/domain/services/pasture_service.dart';
import 'package:v3_climatica_app/domain/services/service_service.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/shared/mappers/service_tool_mapper.dart';
import 'package:v3_climatica_app/presentation/shared/models/tool_item_model.dart';

class MainProvider extends ChangeNotifier {
  LoadingStatusEnum status = LoadingStatusEnum.idle;
  String userName = "";
  List<dynamic> items = [];

  final userService = locator<UserService>();
  final cropService = locator<CropService>();
  final livestockService = locator<LivestockService>();
  final pastureService = locator<PastureService>();
  final serviceService = locator<ServiceService>();

  List<CropModel> userCrop = [];
  List<LivestockModel> userLivestock = [];
  List<PastureModel> userPasture = [];
  List<ServiceModel> serviceList = [];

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

      serviceList = await serviceService.loadService();

      status = LoadingStatusEnum.loaded;
    } catch (_) {
      status = LoadingStatusEnum.error;
    }

    notifyListeners();
  }

  List<ToolItem> get tools {
    return serviceList.map((s) => mapServiceToTool(s.name, s.nameKey)).toList();
  }
  
}
