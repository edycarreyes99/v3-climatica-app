import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/bootstrap/app_bootstrapper.dart';
import 'package:v3_climatica_app/core/providers/farm_provider.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/crop_variety_model.dart';
import 'package:v3_climatica_app/core/enums/sowing_date_priority_enum.dart';
import 'package:v3_climatica_app/domain/services/crop_service.dart';
import 'package:v3_climatica_app/domain/services/crop_variety_service.dart';
import 'package:v3_climatica_app/domain/services/farm_service.dart';
import 'package:v3_climatica_app/domain/services/user_crop_service.dart';
import 'package:v3_climatica_app/domain/services/sowing_date_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum SowingDateStateEnum {
  idle,
  loadingInitialData,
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
  final _sowingDateService = locator<SowingDateService>();

  SowingDateStateEnum _status = SowingDateStateEnum.idle;
  SowingDateStateEnum get status => _status;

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

  CropModel? _selectedCropModel;
  CropModel? get selectedCropModel => _selectedCropModel;

  CropVarietyModel? _selectedCropVarietyModel;
  CropVarietyModel? get selectedCropVarietyModel => _selectedCropVarietyModel;

  DateTimeRange? _dateRange;
  DateTimeRange? get dateRange => _dateRange;

  String? _message;
  String? get message => _message;

  SowingDatePriorityEnum? _priority;
  SowingDatePriorityEnum? get priority => _priority;

  Future<void> fetchInitialData() async {
    _status = SowingDateStateEnum.loadingInitialData;
    notifyListeners();

    try {
      _selectedFarmId = _farmProvider.selectedFarm?.farmId;
      if (_selectedFarmId != null) {
        await _loadCropsForFarm(_selectedFarmId!);
      }

      _status = SowingDateStateEnum.loaded;
    } catch (e) {
      _status = SowingDateStateEnum.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> setFarmId(int farmId) async {
    if (_selectedFarmId == farmId) return;

    _selectedFarmId = farmId;
    _selectedCropId = null;
    _selectedCropModel = null;
    _selectedVarietyId = null;
    _selectedCropVarietyModel = null;
    _cropVarieties = [];
    _dateRange = null;
    _priority = null;
    _message = null;

    _status = SowingDateStateEnum.loadingInitialData;
    notifyListeners();

    try {
      await _loadCropsForFarm(farmId);
      _status = SowingDateStateEnum.loaded;
    } catch (e) {
      _status = SowingDateStateEnum.error;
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
    _selectedCropVarietyModel = null;
    _cropVarieties = [];
    _dateRange = null;
    _priority = null;
    _message = null;
    _status = SowingDateStateEnum.loadingVarieties;
    notifyListeners();

    try {
      _selectedCropModel = await _cropService.getCropById(cropId);
      _cropVarieties = await _cropVarietyService.getByCropId(cropId);
      _status = SowingDateStateEnum.loaded;
    } catch (e) {
      _status = SowingDateStateEnum.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> selectVariety(int? varietyId) async {
    if (_selectedVarietyId == varietyId) return;

    _selectedVarietyId = varietyId;
    _dateRange = null;
    _priority = null;
    _message = null;

    if (varietyId != null) {
      _selectedCropVarietyModel =
          await _cropVarietyService.getCropVarietyById(varietyId);
    } else {
      _selectedCropVarietyModel = null;
    }
    notifyListeners();
  }

  void setDateRange(DateTimeRange? range) {
    _dateRange = range;
    notifyListeners();
  }

  Future<void> linkNewCropsToFarm() async {
    if (_selectedFarmId == null) return;

    _status = SowingDateStateEnum.loadingInitialData;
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

      final updatedCropIds = userCropIds;
      
      bool needsUpdate = false;
      if (updatedCropIds.length != currentCropIds.length) {
        needsUpdate = true;
      } else {
        for (var id in updatedCropIds) {
          if (!currentCropIds.contains(id)) {
            needsUpdate = true;
            break;
          }
        }
      }

      if (needsUpdate) {
        await _farmService.updateFarm(
          farm,
          updatedCropIds,
          [],
          [],
        );
      }

      await _loadCropsForFarm(_selectedFarmId!);
      _status = SowingDateStateEnum.loaded;
    } catch (e) {
      _status = SowingDateStateEnum.error;
    } finally {
      notifyListeners();
    }
  }

  void resetSelection() {
    _selectedFarmId = null;
    _selectedCropId = null;
    _selectedCropModel = null;
    _selectedVarietyId = null;
    _selectedCropVarietyModel = null;
    _farmCrops = [];
    _cropVarieties = [];
    _dateRange = null;
    _priority = null;
    _message = null;
    _status = SowingDateStateEnum.idle;
    notifyListeners();
  }

  bool isValid() {
    return _selectedCropId != null && _selectedVarietyId != null;
  }

  Future<void> getSowingDates() async {
    if (!isValid() || _selectedFarmId == null) return;

    _status = SowingDateStateEnum.loadingInitialData;
    notifyListeners();

    try {
      final response = await _sowingDateService.getSowingDates(
        farmId: _selectedFarmId!,
        cropId: _selectedCropId!,
        cropVarietyId: _selectedVarietyId!,
      );

      if (response.success && response.data != null) {
        _dateRange = DateTimeRange(
          start: response.data!.start,
          end: response.data!.end,
        );
        _message = response.data!.message;
        _priority = SowingDatePriorityEnum.fromValue(response.data!.priority);
        _status = SowingDateStateEnum.loaded;
      } else {
        _status = SowingDateStateEnum.error;
      }
    } catch (e) {
      _status = SowingDateStateEnum.error;
    } finally {
      notifyListeners();
    }
  }
}
