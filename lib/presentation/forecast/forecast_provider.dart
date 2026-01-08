import 'package:flutter/foundation.dart';
import 'package:v3_climatica_app/domain/services/meteoblue_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum ForecastTab { today, tenDays, threeMonths }

class ForecastProvider extends ChangeNotifier {
  final meteoblueService = locator<MeteoblueService>();

  int? _farmId;
  int? get farmId => _farmId;

  // ---- HOY (HTML) ----
  String? todayHtml;
  bool todayLoading = false;
  Object? todayError;

  // ---- 10 DAYS ----
  dynamic tenDaysData;
  bool tenDaysLoading = false;
  Object? tenDaysError;

  // ---- 3 MONTHS ----
  dynamic threeMonthsData;
  bool threeMonthsLoading = false;
  Object? threeMonthsError;

  /// Call this when entering a farm.
  Future<void> enterFarm(int farmId, {bool force = false}) async {
    final farmChanged = _farmId != farmId;
    _farmId = farmId;

    if (farmChanged) {
      // clear old data
      todayHtml = null;
      todayError = null;
      todayLoading = true;

      tenDaysData = null;
      tenDaysError = null;
      tenDaysLoading = true;

      threeMonthsData = null;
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
    final id = _farmId;
    if (id == null) return;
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
    final id = _farmId;
    if (id == null) return;
    if (tenDaysLoading && !force) return;

    tenDaysLoading = true;
    tenDaysError = null;
    notifyListeners();
    try {
      tenDaysData = {};
    } catch (e) {
      tenDaysError = e;
    } finally {
      tenDaysLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadThreeMonths({bool force = false}) async {
    final id = _farmId;
    if (id == null) return;
    if (threeMonthsLoading && !force) return;

    threeMonthsLoading = true;
    threeMonthsError = null;
    notifyListeners();

    try {
      threeMonthsData = {};
    } catch (e) {
      threeMonthsError = e;
    } finally {
      threeMonthsLoading = false;
      notifyListeners();
    }
  }

  void refreshAllFireAndForget({bool clearOld = true}) {
    final id = _farmId;
    if (id == null) return;

    if (clearOld) {
      todayHtml = null;
      tenDaysData = null;
      threeMonthsData = null;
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
