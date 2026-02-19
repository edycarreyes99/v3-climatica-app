import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/sowing_calendar_state_tab_enum.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/farm_crop_model.dart';
import 'package:v3_climatica_app/domain/models/farm_model.dart';
import 'package:v3_climatica_app/domain/models/sowing_calendar_model.dart';
import 'package:v3_climatica_app/domain/services/crop_service.dart';
import 'package:v3_climatica_app/domain/services/farm_crop_service.dart';
import 'package:v3_climatica_app/domain/services/farm_service.dart';
import 'package:v3_climatica_app/domain/services/sowing_calendar_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum SowingCalendarStateEnum {
  idle,
  loadingInitialData,
  loading,
  loaded,
  success,
  error,
  noInternet,
  validateError,
}

class SowingCalendarProvider extends ChangeNotifier {
  final _farmService = locator<FarmService>();
  final _farmCropService = locator<FarmCropService>();
  final _sowingCalendarService = locator<SowingCalendarService>();
  final _cropService = locator<CropService>();
  final _authPreferences = locator<AuthPreferences>();

  SowingCalendarStateEnum _status = SowingCalendarStateEnum.idle;

  SowingCalendarStateEnum get status => _status;

  List<FarmModel> _farms = [];
  List<FarmCropModel> _farmCrops = [];
  List<SowingCalendarModel> _sowingCalendars = [];
  List<CropModel> _allCrops = [];
  List<CropModel> _plantedCrops = [];

  int? _selectedFarmId;
  SowingCalendarStateTabEnum _selectedSowingCalendarStateTab =
      SowingCalendarStateTabEnum.current;

  List<FarmModel> get farms => _farms;

  List<FarmCropModel> get farmCrops => _farmCrops;

  List<SowingCalendarModel> get sowingCalendars => _sowingCalendars;

  List<CropModel> get allCrops => _allCrops;

  List<CropModel> get plantedCrops => _plantedCrops;

  int? get selectedFarmId => _selectedFarmId;

  SowingCalendarStateTabEnum get selectedSowingCalendarStateTab =>
      _selectedSowingCalendarStateTab;

  set selectedFarmId(int? value) {
    _selectedFarmId = value;
    notifyListeners();
  }

  set selectedSowingCalendarStateTab(SowingCalendarStateTabEnum value) {
    _selectedSowingCalendarStateTab = value;
    notifyListeners();
  }

  List<SowingCalendarModel> get filteredSowingCalendars {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return _sowingCalendars.where((sc) {
      if (_selectedFarmId != null && sc.farmId != _selectedFarmId) return false;

      final sowingDate = DateTime.tryParse(sc.sowingDate);
      if (sowingDate == null) return false;

      final isCurrent = !sowingDate.isBefore(today);

      if (_selectedSowingCalendarStateTab == SowingCalendarStateTabEnum.current) {
        return isCurrent;
      } else {
        return !isCurrent;
      }
    }).toList();
  }

  Future<void> fetchInitialData({int? initialFarmId}) async {
    _status = SowingCalendarStateEnum.loadingInitialData;
    notifyListeners();

    try {
      final userId = _authPreferences.getUserId();
      if (userId == null) {
        _status = SowingCalendarStateEnum.error;
        return;
      }

      final results = await Future.wait([
        _farmService.loadFarm(userId),
        _farmCropService.loadFarmCrops(),
        _sowingCalendarService.getAll(),
        _cropService.loadCrop(),
        _cropService.loadPlantedCrops(),
      ]);

      _farms = results[0] as List<FarmModel>;
      _farmCrops = results[1] as List<FarmCropModel>;
      _sowingCalendars = results[2] as List<SowingCalendarModel>;
      _allCrops = results[3] as List<CropModel>;
      _plantedCrops = results[4] as List<CropModel>;

      if (initialFarmId != null) {
        _selectedFarmId = initialFarmId;
      } else if (_farms.isNotEmpty && _selectedFarmId == null) {
        _selectedFarmId = _farms.first.farmId;
      }

      _status = SowingCalendarStateEnum.loaded;
    } catch (e) {
      _status = SowingCalendarStateEnum.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> saveSowingCalendar({
    required int farmId,
    required int cropId,
    DateTime? date,
    int? cropAge,
  }) async {
    try {
      _status = SowingCalendarStateEnum.loading;
      notifyListeners();

      final model = SowingCalendarModel(
        sowingCalendarId: 0,
        farmId: farmId,
        cropId: cropId,
        sowingDate: date?.toIso8601String() ?? '',
        createdAt: DateTime.now(),
        cropAge: cropAge,
      );

      final success = await _sowingCalendarService.insertSowingCalendar(model);

      if (success) {
        _status = SowingCalendarStateEnum.success;
      } else {
        _status = SowingCalendarStateEnum.error;
      }
    } catch (_) {
      _status = SowingCalendarStateEnum.error;
    } finally {
      notifyListeners();
    }
  }
}
