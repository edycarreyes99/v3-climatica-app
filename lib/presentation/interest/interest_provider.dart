import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/user_onboarding_state_enum.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';
import 'package:v3_climatica_app/domain/models/farm_model.dart';
import 'package:v3_climatica_app/domain/models/user_crop_model.dart';
import 'package:v3_climatica_app/domain/models/user_livestock_model.dart';
import 'package:v3_climatica_app/domain/models/user_model.dart';
import 'package:v3_climatica_app/domain/models/user_pasture_model.dart';
import 'package:v3_climatica_app/domain/services/crop_service.dart';
import 'package:v3_climatica_app/domain/services/livestock_service.dart';
import 'package:v3_climatica_app/domain/services/pasture_service.dart';
import 'package:v3_climatica_app/domain/services/farm_service.dart';
import 'package:v3_climatica_app/domain/services/user_crop_service.dart';
import 'package:v3_climatica_app/domain/services/user_livestock_service.dart';
import 'package:v3_climatica_app/domain/services/user_pasture_service.dart';
import 'package:v3_climatica_app/domain/services/user_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum InterestStatus { idle, loading, loaded, noInternet, validateError, error }

class InterestProvider extends ChangeNotifier {
  final cropService = locator<CropService>();
  final livestockService = locator<LivestockService>();
  final pastureService = locator<PastureService>();
  final farmsService = locator<FarmService>();

  final userCropService = locator<UserCropService>();
  final userLivestockService = locator<UserLivestockService>();
  final userPastureService = locator<UserPastureService>();
  final userService = locator<UserService>();
  final AuthPreferences authPreferences = locator<AuthPreferences>();

  InterestStatus _status = InterestStatus.idle;
  InterestStatus get status => _status;

  bool get isLoading => _status == InterestStatus.loading;

  List<CropModel> crops = [];
  List<LivestockModel> livestock = [];
  List<PastureModel> pastures = [];
  List<FarmModel> farms = [];

  List<CropModel> selectedCrops = [];
  List<LivestockModel> selectedBreeds = [];
  List<PastureModel> selectedPastures = [];

  Future<void> loadData() async {
    _status = InterestStatus.loading;
    notifyListeners();

    try {
      // Load each provider from local DB
      crops = await cropService.loadCrop();
      livestock = await livestockService.loadLivestock();
      pastures = await pastureService.loadPasture();

      final userId = authPreferences.getUserId();
      farms = await farmsService.loadFarm(userId!);

      List<UserCropModel> userCrop = await userCropService.loadUserCrop();
      List<UserLivestockModel> userLivestock = await userLivestockService
          .loadUserLivestock();
      List<UserPastureModel> userPasture = await userPastureService
          .loadUserPasture();

      final selectedCropIds = userCrop.map((e) => e.cropId).toList();
      selectedCrops = crops
          .where((c) => selectedCropIds.contains(c.cropId))
          .toList();

      final selectedLivestockIds = userLivestock
          .map((e) => e.livestockId)
          .toList();
      selectedBreeds = livestock
          .where((l) => selectedLivestockIds.contains(l.livestockId))
          .toList();

      final selectedPastureIds = userPasture.map((e) => e.pastureId).toList();
      selectedPastures = pastures
          .where((p) => selectedPastureIds.contains(p.pastureId))
          .toList();

      _status = InterestStatus.loaded;
    } catch (_) {
      _status = InterestStatus.error;
    }

    notifyListeners();
  }

  Future<void> loadDataForFarm(int farmId) async {
    _status = InterestStatus.loading;
    notifyListeners();

    try {
      await loadData();
      final farmCrops = await cropService.loadPlantedCropsByFarm(farmId);
      
      for (var fCrop in farmCrops) {
        if (!selectedCrops.any((c) => c.cropId == fCrop.cropId)) {
          selectedCrops.add(fCrop);
        }
      }
      
      _status = InterestStatus.loaded;
    } catch (_) {
      _status = InterestStatus.error;
    }

    notifyListeners();
  }

  Future<bool> updateSelectedPastures(List<PastureModel> selected) async {
    try {
      final ids = selected.map((e) => e.pastureId).toList();
      _status = InterestStatus.idle;
      final result = await userPastureService.updateUserPasture(ids);
      selectedPastures = selected;
      notifyListeners();
      return result;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateSelectedCrops(List<CropModel> selected) async {
    try {
      final ids = selected.map((e) => e.cropId).toList();
      _status = InterestStatus.idle;
      final result = await userCropService.updateUserCrop(ids);
      selectedCrops = selected;
      notifyListeners();
      return result;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateSelectedLivestock(List<LivestockModel> selected) async {
    try {
      final ids = selected.map((e) => e.livestockId).toList();
      _status = InterestStatus.idle;
      final result = await userLivestockService.updateUserLivestock(ids);
      selectedBreeds = selected;
      notifyListeners();
      return result;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateUserInterest(bool hasFarmData) async {
    try {
      _status = InterestStatus.loading;
      notifyListeners();

      if (!await NetworkUtil.hasConnection()) {
        _status = InterestStatus.noInternet;
        notifyListeners();
        return false;
      }

      UserModel userModel = await userService.getUser();

      bool result = await userService.updateUserInformation(
        userModel.userTypeId,
        hasFarmData
            ? UserOnboardingStateEnum.completed.value
            : UserOnboardingStateEnum.addFirstFarm.value,
        resilienceLevelId: userModel.resilienceLevelId,
        resilienceScore: userModel.resilienceScore,
      );

      if (!result) {
        _status = InterestStatus.validateError;
        notifyListeners();
        return false;
      }

      final resultInterest = await userService.updateUserInterest(true);

      _status = resultInterest
          ? InterestStatus.loaded
          : InterestStatus.validateError;

      notifyListeners();

      return result;
    } catch (_) {
      _status = InterestStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> syncInterestOnly() async {
    try {
      _status = InterestStatus.loading;
      notifyListeners();

      if (!await NetworkUtil.hasConnection()) {
        _status = InterestStatus.noInternet;
        notifyListeners();
        return false;
      }

      final resultInterest = await userService.updateUserInterest(false);
      _status = resultInterest
          ? InterestStatus.loaded
          : InterestStatus.validateError;
      notifyListeners();

      return resultInterest;
    } catch (_) {
      _status = InterestStatus.error;
      notifyListeners();
      return false;
    }
  }
}
