import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/department_model.dart';
import 'package:v3_climatica_app/domain/models/farm_model.dart';
import 'package:v3_climatica_app/domain/models/sowing_calendar_model.dart';
import 'package:v3_climatica_app/domain/services/crop_service.dart';
import 'package:v3_climatica_app/domain/services/department_service.dart';
import 'package:v3_climatica_app/domain/services/farm_service.dart';
import 'package:v3_climatica_app/domain/services/sowing_calendar_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum AddSowingCalendarStateEnum {
  idle,
  loadingInitialData,
  loading,
  success,
  error,
}

class AddSowingCalendarProvider extends ChangeNotifier {
  final _farmService = locator<FarmService>();
  final _sowingCalendarService = locator<SowingCalendarService>();
  final _cropService = locator<CropService>();
  final _departmentService = locator<DepartmentService>();
  final _authPreferences = locator<AuthPreferences>();

  AddSowingCalendarStateEnum _status = AddSowingCalendarStateEnum.idle;
  AddSowingCalendarStateEnum get status => _status;

  List<FarmModel> _farms = [];
  List<FarmModel> get farms => _farms;

  List<CropModel> _plantedCrops = [];
  List<CropModel> get plantedCrops => _plantedCrops;

  int? _selectedFarmId;
  int? get selectedFarmId => _selectedFarmId;

  DepartmentModel? _departmentModel;
  DepartmentModel? get departmentModel => _departmentModel;

  FarmModel? get selectedFarm {
    if (_selectedFarmId == null || _farms.isEmpty) return null;
    try {
      return _farms.firstWhere((f) => f.farmId == _selectedFarmId);
    } catch (_) {
      return null;
    }
  }

  set selectedFarmId(int? value) {
    if (_selectedFarmId != value) {
      _selectedFarmId = value;
      _plantedCrops = [];
      _departmentModel = null;
      _loadDepartment();
      _loadCrops();
      notifyListeners();
    }
  }

  Future<void> _loadCrops() async {
    if (_selectedFarmId != null) {
      _plantedCrops = await _cropService.loadPlantedCropsByFarm(
        _selectedFarmId!,
      );
      notifyListeners();
    } else {
      _plantedCrops = [];
      notifyListeners();
    }
  }

  Future<void> _loadDepartment() async {
    final farm = selectedFarm;
    if (farm != null && farm.departmentId != null) {
      _departmentModel = await _departmentService.getDepartmentById(
        farm.departmentId!,
      );
      notifyListeners();
    } else {
      _departmentModel = null;
      notifyListeners();
    }
  }

  Future<void> fetchInitialData({int? initialFarmId}) async {
    _status = AddSowingCalendarStateEnum.loadingInitialData;
    notifyListeners();

    try {
      final userId = _authPreferences.getUserId();
      if (userId == null) {
        _status = AddSowingCalendarStateEnum.error;
        return;
      }

      final results = await Future.wait([_farmService.loadFarm(userId)]);

      _farms = results[0];

      if (initialFarmId != null) {
        _selectedFarmId = initialFarmId;
      } else if (_farms.isNotEmpty && _selectedFarmId == null) {
        _selectedFarmId = _farms.first.farmId;
      }

      await Future.wait([_loadDepartment(), _loadCrops()]);

      _status = AddSowingCalendarStateEnum.idle;
    } catch (e) {
      _status = AddSowingCalendarStateEnum.error;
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
      _status = AddSowingCalendarStateEnum.loading;
      notifyListeners();

      final model = SowingCalendarModel(
        sowingCalendarId: 0,
        farmId: farmId,
        cropId: cropId,
        sowingDate: date?.toUtc().toIso8601String() ?? '',
        registrationDate: DateTime.now(),
        cropAge: cropAge,
      );

      final success = await _sowingCalendarService.insertSowingCalendar(model);

      if (success) {
        _status = AddSowingCalendarStateEnum.success;
      } else {
        _status = AddSowingCalendarStateEnum.error;
      }
    } catch (_) {
      _status = AddSowingCalendarStateEnum.error;
    } finally {
      notifyListeners();
    }
  }
}
