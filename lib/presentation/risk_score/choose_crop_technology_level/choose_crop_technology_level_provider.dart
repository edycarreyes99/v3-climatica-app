import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/models/technology_level_model.dart';
import 'package:v3_climatica_app/domain/services/technology_level_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum ChooseCropTechnologyLevelStateEnum {
  idle,
  loading,
  loaded,
  error,
}

class ChooseCropTechnologyLevelProvider extends ChangeNotifier {
  final _technologyLevelService = locator<TechnologyLevelService>();

  ChooseCropTechnologyLevelStateEnum _status = ChooseCropTechnologyLevelStateEnum.idle;
  ChooseCropTechnologyLevelStateEnum get status => _status;

  List<TechnologyLevelModel> _technologyLevels = [];
  List<TechnologyLevelModel> get technologyLevels => _technologyLevels;

  int? _selectedTechnologyLevelId;
  int? get selectedTechnologyLevelId => _selectedTechnologyLevelId;

  Future<void> fetchInitialData() async {
    _status = ChooseCropTechnologyLevelStateEnum.loading;
    notifyListeners();

    try {
      _technologyLevels = await _technologyLevelService.loadTechnologyLevels();
      _status = ChooseCropTechnologyLevelStateEnum.loaded;
    } catch (e) {
      _status = ChooseCropTechnologyLevelStateEnum.error;
    } finally {
      notifyListeners();
    }
  }

  void selectTechnologyLevel(int? id) {
    _selectedTechnologyLevelId = id;
    notifyListeners();
  }
}
