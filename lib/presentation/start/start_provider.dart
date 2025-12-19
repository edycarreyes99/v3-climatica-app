import 'dart:math';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/models/farm_highlight_model.dart';
import 'package:v3_climatica_app/domain/services/farm_highlight_service.dart';
import 'package:v3_climatica_app/locator.dart';

class StartProvider extends ChangeNotifier {
  final FarmHighlightService farmHighlightService =
      locator<FarmHighlightService>();

  bool isLoading = false;
  String? error;
  List<FarmHighlightModel> highlights = [];

  Future<void> fetchHighlights() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      await farmHighlightService.syncFarmHighlight();
      highlights = await farmHighlightService.loadFarmHighlight();
    } catch (e) {
      error = e.toString();
      highlights = [];
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
