import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';
import 'package:v3_climatica_app/domain/services/crop_service.dart';
import 'package:v3_climatica_app/domain/services/livestock_service.dart';
import 'package:v3_climatica_app/domain/services/pasture_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum FarmProductionStatus { idle, loading, loaded, noInternet, validateError, error }

class FarmProductionProvider extends ChangeNotifier {

  final cropService = locator<CropService>();
  final livestockService = locator<LivestockService>();
  final pastureService = locator<PastureService>();

  final AuthPreferences authPreferences = locator<AuthPreferences>();

  FarmProductionStatus _status = FarmProductionStatus.idle;
  FarmProductionStatus get status => _status;

  bool get isLoading => _status == FarmProductionStatus.loading;

  List<CropModel> crops = [];
  List<LivestockModel> livestock = [];
  List<PastureModel> pastures = [];

  List<CropModel> selectedCrops = [];
  List<LivestockModel> selectedBreeds = [];
  List<PastureModel> selectedPastures = [];

  Future<void> loadData() async {
    _status = FarmProductionStatus.loading;
    notifyListeners();

    try {

      // Load each provider from local DB
      crops = await cropService.loadCrop();
      livestock = await livestockService.loadLivestock();
      pastures = await pastureService.loadPasture();


      _status = FarmProductionStatus.loaded;
    } catch (e) {
      _status = FarmProductionStatus.error;
    }

    notifyListeners();
  }

  Future<bool> updateSelectedPastures(List<PastureModel> selected) async {
    try {
      _status = FarmProductionStatus.idle;
      selectedPastures = selected;
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateSelectedCrops(List<CropModel> selected) async {
    try {
      _status = FarmProductionStatus.idle;
      selectedCrops = selected;
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateSelectedLivestock(List<LivestockModel> selected) async {
    try {
      _status = FarmProductionStatus.idle;
      selectedBreeds = selected;
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }



}
