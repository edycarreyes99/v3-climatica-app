import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/measurement_unit_model.dart';
import 'package:v3_climatica_app/domain/services/crop_service.dart';
import 'package:v3_climatica_app/domain/services/measurement_unit_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum SoilDetailStateEnum { idle, loading, loaded, error }

class SoilDetailProvider extends ChangeNotifier {
  final _cropService = locator<CropService>();
  final _measurementUnitService = locator<MeasurementUnitService>();

  SoilDetailStateEnum _status = SoilDetailStateEnum.idle;
  SoilDetailStateEnum get status => _status;

  List<CropModel> _crops = [];
  List<CropModel> get crops => _crops;

  MeasurementUnitModel? _measurementUnit;
  MeasurementUnitModel? get measurementUnit => _measurementUnit;

  bool _isFetching = false;
  int? _farmId;

  Future<void> fetchInitialData(int farmId, int measurementUnitId, {bool showLoading = true}) async {
    if (_farmId == farmId) return;
    if (_isFetching) return;
    _isFetching = true;

    if (showLoading) {
      _status = SoilDetailStateEnum.loading;
      notifyListeners();
    }
    
    _farmId = farmId;

    try {
      final futures = await Future.wait([
        _cropService.loadPlantedCropsByFarm(farmId),
        _measurementUnitService.getMeasurementUnitById(measurementUnitId),
      ]);

      _crops = futures[0] as List<CropModel>;
      _measurementUnit = futures[1] as MeasurementUnitModel?;
      
      _status = SoilDetailStateEnum.loaded;
    } catch (_) {
      _status = SoilDetailStateEnum.error;
    } finally {
      _isFetching = false;
      notifyListeners();
    }
  }

  void reset() {
    _crops = [];
    _measurementUnit = null;
    _farmId = null;
    _isFetching = false;
    _status = SoilDetailStateEnum.idle;
    notifyListeners();
  }
}
