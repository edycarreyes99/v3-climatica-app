import 'dart:async';
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/api/dtos/risk_score/risk_score_request_dto.dart';
import 'package:v3_climatica_app/domain/models/technology_level_model.dart';
import 'package:v3_climatica_app/domain/models/producer_experience_model.dart';
import 'package:v3_climatica_app/domain/models/seed_category_model.dart';
import 'package:v3_climatica_app/domain/models/irrigation_water_source_model.dart';
import 'package:v3_climatica_app/domain/services/technology_level_service.dart';
import 'package:v3_climatica_app/domain/services/producer_experience_service.dart';
import 'package:v3_climatica_app/domain/services/seed_category_service.dart';
import 'package:v3_climatica_app/domain/services/irrigation_water_source_service.dart';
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
  final _technologyLevelService = locator<TechnologyLevelService>();
  final _producerExperienceService = locator<ProducerExperienceService>();
  final _seedCategoryService = locator<SeedCategoryService>();
  final _irrigationWaterSourceService = locator<IrrigationWaterSourceService>();

  RiskScoreStateEnum _status = RiskScoreStateEnum.idle;
  RiskScoreStateEnum get status => _status;

  List<CropModel> _allCrops = [];
  List<CropVarietyModel> _cropVarieties = [];
  List<TechnologyLevelModel> _technologyLevels = [];
  List<ProducerExperienceModel> _producerExperiences = [];
  List<SeedCategoryModel> _seedCategories = [];
  List<IrrigationWaterSourceModel> _irrigationWaterSources = [];

  String _searchText = '';
  int? _selectedCropId;
  int? _selectedVarietyId;

  // New fields for risk score request
  int? _farmId;
  int? _technologyLevelId;
  int? _cropAgeYear;
  int? _cropAgeMonth;
  int? _producerExperienceId;
  int? _irrigationWaterSourceId;
  int? _seedCategoryId;
  bool? _hasIrrigationSystem;
  bool? _hasPestControlManagementPlan;
  bool? _hasPreviousExperience;
  int _exactPlantingAge = 0;

  CropModel? _selectedCropModel;
  CropVarietyModel? _selectedCropVarietyModel;
  TechnologyLevelModel? _selectedTechnologyLevel;
  ProducerExperienceModel? _selectedProducerExperience;
  IrrigationWaterSourceModel? _selectedIrrigationWaterSource;
  SeedCategoryModel? _selectedSeedCategory;

  List<CropModel> get allCrops => _allCrops;
  List<CropVarietyModel> get cropVarieties => _cropVarieties;
  List<TechnologyLevelModel> get technologyLevels => _technologyLevels;
  List<ProducerExperienceModel> get producerExperiences => _producerExperiences;
  List<SeedCategoryModel> get seedCategories => _seedCategories;
  List<IrrigationWaterSourceModel> get irrigationWaterSources => _irrigationWaterSources;

  int? get selectedCropId => _selectedCropId;
  int? get selectedVarietyId => _selectedVarietyId;
  int? get farmId => _farmId;
  int? get technologyLevelId => _technologyLevelId;
  int? get cropAgeYear => _cropAgeYear;
  int? get cropAgeMonth => _cropAgeMonth;
  int? get producerExperienceId => _producerExperienceId;
  int? get irrigationWaterSourceId => _irrigationWaterSourceId;
  int? get seedCategoryId => _seedCategoryId;
  bool? get hasIrrigationSystem => _hasIrrigationSystem;
  bool? get hasPestControlManagementPlan => _hasPestControlManagementPlan;
  bool? get hasPreviousExperience => _hasPreviousExperience;
  int get exactPlantingAge => _exactPlantingAge;

  CropModel? get selectedCropModel => _selectedCropModel;
  CropVarietyModel? get selectedCropVarietyModel => _selectedCropVarietyModel;
  TechnologyLevelModel? get selectedTechnologyLevel => _selectedTechnologyLevel;
  ProducerExperienceModel? get selectedProducerExperience => _selectedProducerExperience;
  IrrigationWaterSourceModel? get selectedIrrigationWaterSource => _selectedIrrigationWaterSource;
  SeedCategoryModel? get selectedSeedCategory => _selectedSeedCategory;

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
      final results = await Future.wait([
        _cropService.loadCrop(),
        _technologyLevelService.loadTechnologyLevels(),
        _producerExperienceService.loadProducerExperiences(),
        _seedCategoryService.loadSeedCategories(),
        _irrigationWaterSourceService.loadIrrigationWaterSources(),
      ]);

      _allCrops = results[0] as List<CropModel>;
      _technologyLevels = results[1] as List<TechnologyLevelModel>;
      _producerExperiences = results[2] as List<ProducerExperienceModel>;
      _seedCategories = results[3] as List<SeedCategoryModel>;
      _irrigationWaterSources = results[4] as List<IrrigationWaterSourceModel>;

      _producerExperiences.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      _seedCategories.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

      if (_allCrops.isNotEmpty) {
        _selectedCropId = _allCrops.first.cropId;
        _selectedCropModel = _allCrops.first;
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
    _selectedCropVarietyModel = null;
    _cropVarieties = [];
    _status = RiskScoreStateEnum.loadingVarieties;
    notifyListeners();

    try {
      _selectedCropModel = await _cropService.getCropById(cropId);
      _cropVarieties = await _cropVarietyService.getByCropId(cropId);
      _status = RiskScoreStateEnum.loaded;
    } catch (e) {
      _status = RiskScoreStateEnum.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> selectVariety(int? varietyId) async {
    _selectedVarietyId = varietyId;
    if (varietyId != null) {
      _selectedCropVarietyModel = await _cropVarietyService.getCropVarietyById(varietyId);
    } else {
      _selectedCropVarietyModel = null;
    }
    notifyListeners();
  }

  void setFarmId(int? value) {
    _farmId = value;
    notifyListeners();
  }

  Future<void> setTechnologyLevelId(int? value) async {
    _technologyLevelId = value;
    if (value != null) {
      _selectedTechnologyLevel = await _technologyLevelService.loadTechnologyLevelById(value);
    } else {
      _selectedTechnologyLevel = null;
    }
    notifyListeners();
  }

  void setCropAgeYear(int? value) {
    _cropAgeYear = value;
    notifyListeners();
  }

  void setCropAgeMonth(int? value) {
    _cropAgeMonth = value;
    notifyListeners();
  }

  Future<void> setProducerExperienceId(int? value) async {
    _producerExperienceId = value;
    if (value != null) {
      _selectedProducerExperience = await _producerExperienceService.loadProducerExperienceById(value);
    } else {
      _selectedProducerExperience = null;
    }
    notifyListeners();
  }

  Future<void> setIrrigationWaterSourceId(int? value) async {
    _irrigationWaterSourceId = value;
    if (value != null) {
      _selectedIrrigationWaterSource = await _irrigationWaterSourceService.loadIrrigationWaterSourceById(value);
    } else {
      _selectedIrrigationWaterSource = null;
    }
    notifyListeners();
  }

  Future<void> setSeedCategoryId(int? value) async {
    _seedCategoryId = value;
    if (value != null) {
      _selectedSeedCategory = await _seedCategoryService.loadSeedCategoryById(value);
    } else {
      _selectedSeedCategory = null;
    }
    notifyListeners();
  }

  void setHasIrrigationSystem(bool? value) {
    _hasIrrigationSystem = value;
    if (value != true) {
      _irrigationWaterSourceId = null;
    }
    notifyListeners();
  }

  void setHasPestControlManagementPlan(bool? value) {
    _hasPestControlManagementPlan = value;
    notifyListeners();
  }

  void setHasPreviousExperience(bool? value) {
    _hasPreviousExperience = value;
    notifyListeners();
  }

  void setExactPlantingAge(int value) {
    _exactPlantingAge = value;
    notifyListeners();
  }

  void resetSelection() {
    _selectedCropId = null;
    _selectedCropModel = null;
    _selectedVarietyId = null;
    _selectedCropVarietyModel = null;
    _cropVarieties = [];
    _searchText = '';
    _farmId = null;
    _technologyLevelId = null;
    _selectedTechnologyLevel = null;
    _cropAgeYear = null;
    _cropAgeMonth = null;
    _producerExperienceId = null;
    _selectedProducerExperience = null;
    _irrigationWaterSourceId = null;
    _selectedIrrigationWaterSource = null;
    _seedCategoryId = null;
    _selectedSeedCategory = null;
    _hasIrrigationSystem = null;
    _hasPestControlManagementPlan = null;
    _hasPreviousExperience = null;
    _exactPlantingAge = 0;
    notifyListeners();
  }

  void resetQuestions() {
    _cropAgeYear = null;
    _cropAgeMonth = null;
    _producerExperienceId = null;
    _selectedProducerExperience = null;
    _irrigationWaterSourceId = null;
    _selectedIrrigationWaterSource = null;
    _seedCategoryId = null;
    _selectedSeedCategory = null;
    _hasIrrigationSystem = null;
    _hasPestControlManagementPlan = null;
    _hasPreviousExperience = null;
    _exactPlantingAge = 0;
    notifyListeners();
  }

  RiskScoreRequestDto toRequestDto() {
    return RiskScoreRequestDto(
      cropId: _selectedCropId ?? 0,
      cropVarietyId: _selectedVarietyId ?? 0,
      farmId: _farmId ?? 0,
      technologyLevelId: _technologyLevelId ?? 0,
      cropAgeYear: _cropAgeYear ?? 0,
      cropAgeMonth: _cropAgeMonth ?? 0,
      producerExperienceId: _producerExperienceId ?? 0,
      irrigationWaterSourceId: _irrigationWaterSourceId ?? 0,
      seedCategoryId: _seedCategoryId ?? 0,
      hasIrrigationSystem: _hasIrrigationSystem ?? false,
      hasPestControlManagementPlan: _hasPestControlManagementPlan ?? false,
      hasPreviousExperience: _hasPreviousExperience ?? false,
      exactPlantingAge: _exactPlantingAge,
    );
  }

  bool isValid(bool isPerennial) {
    bool hasValidIrrigation = false;
    if (_hasIrrigationSystem == true) {
      hasValidIrrigation = _irrigationWaterSourceId != null;
    } else if (_hasIrrigationSystem == false) {
      hasValidIrrigation = true;
    }

    bool baseValid = _selectedCropId != null &&
        _selectedVarietyId != null &&
        _technologyLevelId != null &&
        _hasPreviousExperience != null &&
        _producerExperienceId != null &&
        _seedCategoryId != null &&
        hasValidIrrigation &&
        _hasPestControlManagementPlan != null;

    if (!isPerennial) return baseValid;
    return baseValid && _cropAgeYear != null && _cropAgeMonth != null;
  }
}
