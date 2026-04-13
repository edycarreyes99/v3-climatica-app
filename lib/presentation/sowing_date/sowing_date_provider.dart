import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/bootstrap/app_bootstrapper.dart';
import 'package:v3_climatica_app/core/providers/farm_provider.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/crop_variety_model.dart';
import 'package:v3_climatica_app/domain/services/crop_service.dart';
import 'package:v3_climatica_app/domain/services/crop_variety_service.dart';
import 'package:v3_climatica_app/domain/services/farm_service.dart';
import 'package:v3_climatica_app/domain/services/user_crop_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum SowingDateState {
  idle,
  loading,
  loadingVarieties,
  loaded,
  error,
}

class SowingDateProvider extends ChangeNotifier {
  final _authPreferences = locator<AuthPreferences>();
  final _farmProvider = locator<FarmProvider>();
  final _farmService = locator<FarmService>();
  final _cropService = locator<CropService>();
  final _cropVarietyService = locator<CropVarietyService>();
  final _userCropService = locator<UserCropService>();
  final _bootstrapper = locator<AppBootstrapper>();

  SowingDateState _status = SowingDateState.idle;
  SowingDateState get status => _status;

  int? _selectedFarmId;
  int? get selectedFarmId => _selectedFarmId;

  List<CropModel> _farmCrops = [];
  List<CropModel> get farmCrops => _farmCrops;

  int? _selectedCropId;
  int? get selectedCropId => _selectedCropId;

  List<CropVarietyModel> _cropVarieties = [];
  List<CropVarietyModel> get cropVarieties => _cropVarieties;

  int? _selectedVarietyId;
  int? get selectedVarietyId => _selectedVarietyId;

  DateTimeRange? _dateRange;
  DateTimeRange? get dateRange => _dateRange;

  Future<void> loadInitialData() async {
    _status = SowingDateState.loading;
    notifyListeners();

    try {
      _selectedFarmId = _farmProvider.selectedFarm?.farmId;
      if (_selectedFarmId != null) {
        await _loadCropsForFarm(_selectedFarmId!);
      }

      _status = SowingDateState.loaded;
    } catch (e) {
      _status = SowingDateState.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> setFarmId(int farmId) async {
    if (_selectedFarmId == farmId) return;

    _selectedFarmId = farmId;
    _selectedCropId = null;
    _selectedVarietyId = null;
    _cropVarieties = [];

    _status = SowingDateState.loading;
    notifyListeners();

    try {
      await _loadCropsForFarm(farmId);
      _status = SowingDateState.loaded;
    } catch (e) {
      _status = SowingDateState.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> _loadCropsForFarm(int farmId) async {
    _farmCrops = await _cropService.loadPlantedCropsByFarm(farmId);
  }

  Future<void> selectCrop(int cropId) async {
    if (_selectedCropId == cropId) return;

    _selectedCropId = cropId;
    _selectedVarietyId = null;
    _cropVarieties = [];
    _status = SowingDateState.loadingVarieties;
    notifyListeners();

    try {
      _cropVarieties = await _cropVarietyService.getByCropId(cropId);
      _status = SowingDateState.loaded;
    } catch (e) {
      _status = SowingDateState.error;
    } finally {
      notifyListeners();
    }
  }

  void selectVariety(int? varietyId) {
    _selectedVarietyId = varietyId;
    notifyListeners();
  }

  void setDateRange(DateTimeRange? range) {
    _dateRange = range;
    notifyListeners();
  }

  Future<void> linkNewCropsToFarm() async {
    if (_selectedFarmId == null) return;

    _status = SowingDateState.loading;
    notifyListeners();

    try {
      await _bootstrapper.refreshMainData();

      final userCrops = await _userCropService.loadUserCrop();
      final userCropIds = userCrops.map((e) => e.cropId).toList();

      final userId = _authPreferences.getUserId();
      final farms = await _farmService.loadFarm(userId!);
      final farm = farms.firstWhere(
        (element) => element.farmId == _selectedFarmId,
      );

      final currentCrops = await _cropService.loadPlantedCropsByFarm(
        _selectedFarmId!,
      );
      final currentCropIds = currentCrops.map((e) => e.cropId).toList();

      final newCropIds = userCropIds
          .where((id) => !currentCropIds.contains(id))
          .toList();

      if (newCropIds.isNotEmpty) {
        final updatedCropIds = [...currentCropIds, ...newCropIds];

        await _farmService.updateFarm(
          farm,
          updatedCropIds,
          [],
          [],
        );
      }

      await _loadCropsForFarm(_selectedFarmId!);
      _status = SowingDateState.loaded;
    } catch (e) {
      _status = SowingDateState.error;
    } finally {
      notifyListeners();
    }
  }

  void reset() {
    _selectedFarmId = null;
    _selectedCropId = null;
    _selectedVarietyId = null;
    _farmCrops = [];
    _cropVarieties = [];
    _dateRange = null;
    _status = SowingDateState.idle;
    notifyListeners();
  }
}
