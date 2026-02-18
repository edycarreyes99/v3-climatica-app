import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/farm_crop_model.dart';
import 'package:v3_climatica_app/domain/models/farm_model.dart';
import 'package:v3_climatica_app/domain/models/sowing_calendar_model.dart';
import 'package:v3_climatica_app/domain/services/farm_crop_service.dart';
import 'package:v3_climatica_app/domain/services/farm_service.dart';
import 'package:v3_climatica_app/domain/services/sowing_calendar_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum SowingCalendarStateEnum { idle, loadingInitialData, loading, loaded, error }

class SowingCalendarProvider extends ChangeNotifier {
  final _farmService = locator<FarmService>();
  final _farmCropService = locator<FarmCropService>();
  final _sowingCalendarService = locator<SowingCalendarService>();
  final _authPreferences = locator<AuthPreferences>();

  SowingCalendarStateEnum _status = SowingCalendarStateEnum.idle;

  SowingCalendarStateEnum get status => _status;

  List<FarmModel> _farms = [];
  List<FarmCropModel> _farmCrops = [];
  List<SowingCalendarModel> _sowingCalendars = [];

  List<FarmModel> get farms => _farms;

  List<FarmCropModel> get farmCrops => _farmCrops;

  List<SowingCalendarModel> get sowingCalendars => _sowingCalendars;

  Future<void> fetchInitialData() async {
    _status = SowingCalendarStateEnum.loadingInitialData;
    notifyListeners();

    try {
      final userId = _authPreferences.getUserId();
      if (userId == null) {
        _status = SowingCalendarStateEnum.error;
        return;
      }

      // Parallel fetching for efficiency
      final results = await Future.wait([
        _farmService.loadFarm(userId),
        _farmCropService.loadFarmCrops(),
        _sowingCalendarService.getAll(),
      ]);

      _farms = results[0] as List<FarmModel>;
      _farmCrops = results[1] as List<FarmCropModel>;
      _sowingCalendars = results[2] as List<SowingCalendarModel>;
      _status = SowingCalendarStateEnum.loaded;
    } catch (e) {
      _status = SowingCalendarStateEnum.error;
    } finally {
      notifyListeners();
    }
  }
}
