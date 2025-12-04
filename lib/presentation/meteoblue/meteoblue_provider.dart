import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/core/services/location_service.dart';
import 'package:v3_climatica_app/presentation/meteoblue/utils/meteoblue_html_util.dart';

enum MeteoblueStatus {
  idle,
  loading,
  noInternet,
  noLocationPermission,
  gpsDisabled,
  loaded,
  error,
}

class MeteoblueProvider extends ChangeNotifier {
  MeteoblueStatus _status = MeteoblueStatus.idle;
  MeteoblueStatus get status => _status;

  String? html;

  bool _isProcessing = false;

  void _setStatus(MeteoblueStatus newStatus) {
    _status = newStatus;
    notifyListeners();
  }

  Future<void> initializeMap() async {
    if (_isProcessing) return;
    _isProcessing = true;

    _setStatus(MeteoblueStatus.loading);

    if (!await NetworkUtil.hasConnection()) {
      _setStatus(MeteoblueStatus.noInternet);
      _isProcessing = false;
      return;
    }

    final position = await LocationService.requestLocation();

    if (position == null) {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();

      _setStatus(
        serviceEnabled
            ? MeteoblueStatus.noLocationPermission
            : MeteoblueStatus.gpsDisabled,
      );

      _isProcessing = false;
      return;
    }

    try {
      html = buildMeteoblueHtmlUtil(
        lat: position.latitude,
        lng: position.longitude,
      );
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
