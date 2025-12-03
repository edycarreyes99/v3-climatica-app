import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/domain/services/meteoblue_service.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/meteoblue/utils/meteoblue_html_util.dart';

enum MeteoblueStatus { idle, loading, loaded, noInternet, error }

class MeteoblueProvider extends ChangeNotifier {
  MeteoblueStatus _status = MeteoblueStatus.idle;
  MeteoblueStatus get status => _status;

  bool get isLoading => _status == MeteoblueStatus.loading;

  final inventoryService = locator<MeteoblueService>();

  Map<String, dynamic>? inventoryJson;
  String? html;

  Future<void> loadInventoryAndPrepareHtml({
    required double lat,
    required double lng,
  }) async {
    _status = MeteoblueStatus.loading;
    notifyListeners();

    try {
      if (!await NetworkUtil.hasConnection()) {
        _status = MeteoblueStatus.noInternet;
        notifyListeners();
        return;
      }

      html = buildMeteoblueHtmlUtil(
        lat: lat,
        lng: lng,
      );
      
      _status = MeteoblueStatus.loaded;
    } catch (e) {
      _status = MeteoblueStatus.error;
    }

    notifyListeners();
  }

  void reset() {
    _status = MeteoblueStatus.idle;
    html = null;
    inventoryJson = null;
    notifyListeners();
  }
}
