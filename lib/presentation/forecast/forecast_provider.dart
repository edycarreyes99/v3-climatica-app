import 'package:flutter/foundation.dart';
import 'package:v3_climatica_app/domain/services/meteoblue_service.dart';
import 'package:v3_climatica_app/locator.dart';
// importa tus servicios de 10 días y 3 meses aquí

enum ForecastTab { today, tenDays, threeMonths }

class ForecastProvider extends ChangeNotifier {
  // final TenDaysService tenDaysService;
  // final ThreeMonthsService threeMonthsService;
  final meteoblueService = locator<MeteoblueService>();

  int? _farmId;
  int? get farmId => _farmId;

  // ---- HOY (HTML) ----
  String? todayHtml;
  bool todayLoading = false;
  Object? todayError;

  // ---- 10 DÍAS ----
  dynamic tenDaysData;
  bool tenDaysLoading = false;
  Object? tenDaysError;

  // ---- 3 MESES ----
  dynamic threeMonthsData;
  bool threeMonthsLoading = false;
  Object? threeMonthsError;

  /// Llamar cuando el usuario entra a Forecast o cambia la finca.
  /// Esto dispara las 3 peticiones separadas.
  Future<void> enterFarm(int farmId, {bool force = false}) async {
    final farmChanged = _farmId != farmId;
    _farmId = farmId;

    if (farmChanged) {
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

    loadToday(force: force);
    loadTenDays(force: force);
    loadThreeMonths(force: force);
  }

  // ---------- CARGAS REUTILIZABLES ----------
  Future<void> loadToday({bool force = false}) async {
    final id = _farmId;
    if (id == null) return;

    // evita duplicados si ya está cargando
    if (todayLoading) return;

    todayLoading = true;
    todayError = null;
    notifyListeners();

    try {
      // ✅ HTML viene del servicio, pero el Provider decide cuándo llamarlo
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
    if (tenDaysLoading) return;

    tenDaysLoading = true;
    tenDaysError = null;
    notifyListeners();

    try {
      // TODO: aquí llamas tu servicio real
      // tenDaysData = await tenDaysService.getTenDays(id, force: force);
      tenDaysData = {"farmId": id, "mock": "10 days"};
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
    if (threeMonthsLoading) return;

    threeMonthsLoading = true;
    threeMonthsError = null;
    notifyListeners();

    try {
      // TODO: aquí llamas tu servicio real
      // threeMonthsData = await threeMonthsService.getThreeMonths(id, force: force);
      threeMonthsData = {"farmId": id, "mock": "3 months"};
    } catch (e) {
      threeMonthsError = e;
    } finally {
      threeMonthsLoading = false;
      notifyListeners();
    }
  }

  /// Refresh global (pull-to-refresh de toda la pantalla)
  Future<void> refreshAll() async {
    await Future.wait([
      loadToday(force: true),
      loadTenDays(force: true),
      loadThreeMonths(force: true),
    ]);
  }
}
