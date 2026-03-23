import 'package:flutter/foundation.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/domain/models/department_model.dart';
import 'package:v3_climatica_app/domain/models/farm_model.dart';
import 'package:v3_climatica_app/domain/models/forecast_ten_day_model.dart';
import 'package:v3_climatica_app/domain/models/forecast_three_month_model.dart';
import 'package:v3_climatica_app/domain/services/department_service.dart';
import 'package:v3_climatica_app/domain/services/forecast_service.dart';
import 'package:v3_climatica_app/domain/services/meteoblue_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum ForecastTab { today, tenDays, threeMonths }

enum ForecastStatus { idle, loading, loaded, error, noInternet, noData }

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
  ForecastStatus tenDaysStatus = ForecastStatus.idle;

  // ---- 3 MONTHS ----
  ForecastThreeMonthModel? forecastThreeMonthModel;
  bool threeMonthsLoading = false;
  Object? threeMonthsError;
  ForecastStatus threeMonthsStatus = ForecastStatus.idle;

  DateTime? _lastNoInternetAt;
  // --- NO INTERNET POPUP LOGIC MULTIPLE LISTINER ----
  bool shouldShowNoInternetPopup() {
    final now = DateTime.now();
    if (_lastNoInternetAt == null ||
        now.difference(_lastNoInternetAt!).inSeconds > 3) {
      _lastNoInternetAt = now;
      return true;
    }
    return false;
  }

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
    if (id == null) {
      tenDaysLoading = false;
      tenDaysError = null;
      tenDaysStatus = ForecastStatus.noData;
      notifyListeners();
      return;
    }
    if (tenDaysLoading && !force) return;

    _departmentModel = await departmentService.getDepartmentById(id);

    tenDaysLoading = true;
    tenDaysError = null;
    tenDaysStatus = ForecastStatus.loading;
    notifyListeners();

    try {
      if (await NetworkUtil.hasConnection()) {
        forecastTenDayModel = await forecastService.getFarmTenDay(
          _farm!.farmId,
        );

        if (forecastTenDayModel == null) {
          tenDaysStatus = ForecastStatus.noData;
        } else {
          tenDaysStatus = ForecastStatus.loaded;
        }
      } else {
        tenDaysStatus = ForecastStatus.noInternet;
      }
    } catch (e) {
      tenDaysError = e;
      tenDaysStatus = ForecastStatus.error;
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
    threeMonthsStatus = ForecastStatus.loading;
    notifyListeners();

    try {
      if (await NetworkUtil.hasConnection()) {
        forecastThreeMonthModel = await forecastService.getFarmThreeMonth(
          _farm!.farmId,
        );

        if (forecastThreeMonthModel == null) {
          threeMonthsStatus = ForecastStatus.noData;
        } else {
          threeMonthsStatus = ForecastStatus.loaded;
        }
      } else {
        threeMonthsStatus = ForecastStatus.noInternet;
      }
    } catch (e) {
      threeMonthsError = e;
      threeMonthsStatus = ForecastStatus.error;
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

    tenDaysStatus = ForecastStatus.idle;
    threeMonthsStatus = ForecastStatus.idle;

    notifyListeners();

    loadToday(force: true);
    loadTenDays(force: true);
    loadThreeMonths(force: true);
  }
}
