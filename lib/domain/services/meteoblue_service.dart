import 'package:flutter/foundation.dart';
import 'package:v3_climatica_app/data/api/controllers/meteoblue_controller.dart';

class MeteoblueService extends ChangeNotifier {
  final MeteoblueController meteoblueController;

  MeteoblueService({required this.meteoblueController});

  final Map<int, String> _dailyHtmlCache = {};
  final Map<int, Future<String>> _inFlight = {};

  Future<String> getDailyHtml(
    int farmId, {
    bool force = false,
    bool cache = true,
  }) async {
    if (!force && cache) {
      final cached = _dailyHtmlCache[farmId];
      if (cached != null && cached.isNotEmpty) return cached;
    }
    final inflight = _inFlight[farmId];
    if (inflight != null) return inflight;

    final future = meteoblueController.getFarmDailyWidget(farmId);
    _inFlight[farmId] = future;

    try {
      final html = await future;
      if (cache) _dailyHtmlCache[farmId] = html;
      return html;
    } finally {
      _inFlight.remove(farmId);
    }
  }

  void clearCache({int? farmId}) {
    if (farmId != null) {
      _dailyHtmlCache.remove(farmId);
      _inFlight.remove(farmId);
    } else {
      _dailyHtmlCache.clear();
      _inFlight.clear();
    }
    notifyListeners();
  }
}
