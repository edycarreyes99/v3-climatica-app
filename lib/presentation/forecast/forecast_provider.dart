import 'package:flutter/foundation.dart';
import 'package:v3_climatica_app/domain/models/department_model.dart';
import 'package:v3_climatica_app/domain/models/farm_model.dart';
import 'package:v3_climatica_app/domain/models/forecast_ten_day_model.dart';
import 'package:v3_climatica_app/domain/models/forecast_three_month_model.dart';
import 'package:v3_climatica_app/domain/services/department_service.dart';
import 'package:v3_climatica_app/domain/services/forecast_service.dart';
import 'package:v3_climatica_app/domain/services/meteoblue_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum ForecastTab { today, tenDays, threeMonths }

class ForecastProvider extends ChangeNotifier {
  final meteoblueService = locator<MeteoblueService>();
  final departmentService = locator<DepartmentService>();
  final forecastService = locator<ForecastService>();

  FarmModel? _farm;
  FarmModel? get farm => _farm;
  DepartmentModel? _departmentModel;
  DepartmentModel? get departmentModel => _departmentModel;

  // ---- TODAY----
  String? todayHtml;
  bool todayLoading = false;
  Object? todayError;

  // ---- 10 DAYS ----
  ForecastTenDayModel? forecastTenDayModel;
  bool tenDaysLoading = false;
  Object? tenDaysError;

  // ---- 3 MONTHS ----
  ForecastThreeMonthModel? forecastThreeMonthModel;
  bool threeMonthsLoading = false;
  Object? threeMonthsError;
  
  /// Call this when entering a farm.
  Future<void> enterFarm(FarmModel farm, {bool force = false}) async {
    final farmChanged = farm != _farm;

    _farm = farm;

    if (farmChanged) {
      _departmentModel = null;
      // clear old data
      todayHtml = null;
      todayError = null;
      todayLoading = true;

      forecastTenDayModel = null;
      tenDaysError = null;
      tenDaysLoading = true;

      forecastThreeMonthModel = null;
      threeMonthsError = null;
      threeMonthsLoading = true;

      notifyListeners();
    }

    // if changed farm, always force reload
    final effectiveForce = force || farmChanged;

    // load all data separately
    loadToday(force: effectiveForce);
    loadTenDays(force: effectiveForce);
    loadThreeMonths(force: effectiveForce);
  }

  Future<void> loadToday({bool force = false}) async {
    if (_farm == null) return;
    final id = _farm!.farmId;
    if (todayLoading && !force) return;

    todayLoading = true;
    todayError = null;
    notifyListeners();

    try {
      todayHtml = await meteoblueService.getDailyHtml(id, force: force);
    } catch (e) {
      todayError = e;
    } finally {
      todayLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadTenDays({bool force = false}) async {
    if (_farm == null) return;
    final id = _farm!.departmentId;
    if (id == null) return;
    if (tenDaysLoading && !force) return;

    _departmentModel = await departmentService.getDepartmentById(id);

    tenDaysLoading = true;
    tenDaysError = null;
    notifyListeners();
    try {
      forecastTenDayModel = await forecastService.getFarmTenDay(_farm!.farmId);
    } catch (e) {
      tenDaysError = e;
    } finally {
      tenDaysLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadThreeMonths({bool force = false}) async {
    if (_farm == null) return;
    if (threeMonthsLoading && !force) return;

    threeMonthsLoading = true;
    threeMonthsError = null;
    notifyListeners();

    try {
      forecastThreeMonthModel = await forecastService.getFarmThreeMonth(
        _farm!.farmId,
      );
    } catch (e) {
      threeMonthsError = e;
    } finally {
      threeMonthsLoading = false;
      notifyListeners();
    }
  }

  void refreshAllFireAndForget({bool clearOld = true}) {
    final farm = _farm;
    if (farm == null) return;

    if (clearOld) {
      todayHtml = null;
      forecastTenDayModel = null;
      forecastThreeMonthModel = null;
    }

    todayError = null;
    tenDaysError = null;
    threeMonthsError = null;

    todayLoading = true;
    tenDaysLoading = true;
    threeMonthsLoading = true;

    notifyListeners();

    loadToday(force: true);
    loadTenDays(force: true);
    loadThreeMonths(force: true);
  }
}
