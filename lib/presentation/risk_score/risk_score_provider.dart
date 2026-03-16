import 'dart:async';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/crop_variety_model.dart';
import 'package:v3_climatica_app/domain/services/crop_service.dart';
import 'package:v3_climatica_app/domain/services/crop_variety_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum RiskScoreStateEnum {
  idle,
  loadingInitialData,
  loadingVarieties,
  loaded,
  error,
}

class RiskScoreProvider extends ChangeNotifier {
  final _cropService = locator<CropService>();
  final _cropVarietyService = locator<CropVarietyService>();

  RiskScoreStateEnum _status = RiskScoreStateEnum.idle;
  RiskScoreStateEnum get status => _status;

  List<CropModel> _allCrops = [];
  List<CropVarietyModel> _cropVarieties = [];
  String _searchText = '';
  int? _selectedCropId;
  int? _selectedVarietyId;

  List<CropModel> get allCrops => _allCrops;
  List<CropVarietyModel> get cropVarieties => _cropVarieties;
  int? get selectedCropId => _selectedCropId;
  int? get selectedVarietyId => _selectedVarietyId;

  List<CropModel> get filteredCrops {
    if (_searchText.isEmpty) {
      return _allCrops;
    }
    final lowerQuery = _searchText.toLowerCase();
    return _allCrops.where((c) {
      return c.name.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  Future<void> fetchInitialData() async {
    _status = RiskScoreStateEnum.loadingInitialData;
    notifyListeners();

    try {
      _allCrops = await _cropService.loadCrop();

      if (_allCrops.isNotEmpty) {
        _selectedCropId = _allCrops.first.cropId;
        _cropVarieties = await _cropVarietyService.getByCropId(
          _selectedCropId!,
        );
      }

      _status = RiskScoreStateEnum.loaded;
    } catch (e) {
      _status = RiskScoreStateEnum.error;
    } finally {
      notifyListeners();
    }
  }

  void filterCrops(String query) {
    _searchText = query;
    notifyListeners();
  }

  Future<void> selectCrop(int cropId) async {
    if (_selectedCropId == cropId) return;

    _selectedCropId = cropId;
    _selectedVarietyId = null;
    _cropVarieties = [];
    _status = RiskScoreStateEnum.loadingVarieties;
    notifyListeners();

    try {
      _cropVarieties = await _cropVarietyService.getByCropId(cropId);
      _status = RiskScoreStateEnum.loaded;
    } catch (e) {
      _status = RiskScoreStateEnum.error;
    } finally {
      notifyListeners();
    }
  }

  void selectVariety(int? varietyId) {
    _selectedVarietyId = varietyId;
    notifyListeners();
  }

  void resetSelection() {
    _selectedCropId = null;
    _selectedVarietyId = null;
    _cropVarieties = [];
    _searchText = '';
    notifyListeners();
  }
}
