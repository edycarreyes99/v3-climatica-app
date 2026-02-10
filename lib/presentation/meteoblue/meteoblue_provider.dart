import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/presentation/meteoblue/utils/meteoblue_html_util.dart';

enum MeteoblueStatus { idle, loading, noInternet, loaded, error }

class MeteoblueProvider extends ChangeNotifier {
  MeteoblueStatus _status = MeteoblueStatus.idle;
  MeteoblueStatus get status => _status;

  String? html;

  bool _isProcessing = false;

  void _setStatus(MeteoblueStatus newStatus) {
    _status = newStatus;
    notifyListeners();
  }

  Future<void> initializeWithCoords({
    required double lat,
    required double lng,
  }) async {
    if (_isProcessing) return;
    _isProcessing = true;

    _setStatus(MeteoblueStatus.loading);

    if (!await NetworkUtil.hasConnection()) {
      _setStatus(MeteoblueStatus.noInternet);
      _isProcessing = false;
      return;
    }

    try {
      html = buildMeteoblueHtmlUtil(lat: lat, lng: lng);
      _setStatus(MeteoblueStatus.loaded);
    } catch (_) {
      _setStatus(MeteoblueStatus.error);
    }

    _isProcessing = false;
  }

  void reset() {
    _status = MeteoblueStatus.idle;
    html = null;
    _isProcessing = false;
    notifyListeners();
  }
}
