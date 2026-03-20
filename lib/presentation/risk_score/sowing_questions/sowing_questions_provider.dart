import 'package:flutter/foundation.dart';
import 'package:v3_climatica_app/data/db/entities/producer_experience_entity.dart';
import 'package:v3_climatica_app/data/db/entities/seed_category_entity.dart';
import 'package:v3_climatica_app/data/db/entities/irrigation_water_source_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/producer_experience_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/seed_category_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/irrigation_water_source_repository.dart';

enum SowingQuestionsStatusEnum {
  idle,
  loadingInitialData,
  loading,
  loaded,
  error,
}

class SowingQuestionsProvider extends ChangeNotifier {
  final ProducerExperienceRepository _producerExperienceRepository;
  final SeedCategoryRepository _seedCategoryRepository;
  final IrrigationWaterSourceRepository _irrigationWaterSourceRepository;

  SowingQuestionsProvider({
    required ProducerExperienceRepository producerExperienceRepository,
    required SeedCategoryRepository seedCategoryRepository,
    required IrrigationWaterSourceRepository irrigationWaterSourceRepository,
  }) : _producerExperienceRepository = producerExperienceRepository,
       _seedCategoryRepository = seedCategoryRepository,
       _irrigationWaterSourceRepository = irrigationWaterSourceRepository;

  List<ProducerExperienceEntity> _producerExperiences = [];
  List<ProducerExperienceEntity> get producerExperiences =>
      _producerExperiences;

  List<SeedCategoryEntity> _seedCategories = [];
  List<SeedCategoryEntity> get seedCategories => _seedCategories;

  List<IrrigationWaterSourceEntity> _irrigationWaterSources = [];
  List<IrrigationWaterSourceEntity> get irrigationWaterSources =>
      _irrigationWaterSources;

  SowingQuestionsStatusEnum _status = SowingQuestionsStatusEnum.idle;
  SowingQuestionsStatusEnum get status => _status;
  int? _selectedYears;
  int? get selectedYears => _selectedYears;

  int? _selectedMonths;
  int? get selectedMonths => _selectedMonths;

  bool? _cultivatedBefore;
  bool? get cultivatedBefore => _cultivatedBefore;

  int? _previousExperience;
  int? get previousExperience => _previousExperience;

  int? _seedOrigin;
  int? get seedOrigin => _seedOrigin;

  bool? _hasIrrigationSystem;
  bool? get hasIrrigationSystem => _hasIrrigationSystem;

  int? _irrigationSource;
  int? get irrigationSource => _irrigationSource;

  bool? _appliesPestControl;
  bool? get appliesPestControl => _appliesPestControl;

  String? get previousExperienceName => _producerExperiences
      .where((e) => e.producerExperienceId == _previousExperience)
      .firstOrNull
      ?.name;

  String? get seedOriginName => _seedCategories
      .where((e) => e.seedCategoryId == _seedOrigin)
      .firstOrNull
      ?.name;

  String? get irrigationSourceName => _irrigationWaterSources
      .where((e) => e.irrigationWaterSourceId == _irrigationSource)
      .firstOrNull
      ?.name;

  void selectYears(int? years) {
    _selectedYears = years;
    notifyListeners();
  }

  void selectMonths(int? months) {
    _selectedMonths = months;
    notifyListeners();
  }

  void selectCultivatedBefore(bool? val) {
    _cultivatedBefore = val;
    notifyListeners();
  }

  void selectPreviousExperience(int? val) {
    _previousExperience = val;
    notifyListeners();
  }

  void selectSeedOrigin(int? val) {
    _seedOrigin = val;
    notifyListeners();
  }

  void selectHasIrrigationSystem(bool? val) {
    _hasIrrigationSystem = val;
    if (val != true) {
      _irrigationSource = null;
    }
    notifyListeners();
  }

  void selectIrrigationSource(int? val) {
    _irrigationSource = val;
    notifyListeners();
  }

  void selectAppliesPestControl(bool? val) {
    _appliesPestControl = val;
    notifyListeners();
  }

  void reset() {
    _selectedYears = null;
    _selectedMonths = null;
    _cultivatedBefore = null;
    _previousExperience = null;
    _seedOrigin = null;
    _hasIrrigationSystem = null;
    _irrigationSource = null;
    _appliesPestControl = null;
    notifyListeners();
  }

  bool isValid(bool isPerennial) {
    bool hasValidIrrigation = false;
    if (_hasIrrigationSystem == true) {
      hasValidIrrigation = _irrigationSource != null;
    } else if (_hasIrrigationSystem == false) {
      hasValidIrrigation = true;
    }

    bool baseValid =
        _cultivatedBefore != null &&
        _previousExperience != null &&
        _seedOrigin != null &&
        hasValidIrrigation &&
        _appliesPestControl != null;

    if (!isPerennial) return baseValid;
    return baseValid && _selectedYears != null && _selectedMonths != null;
  }

  Future<void> loadInitialData() async {
    _status = SowingQuestionsStatusEnum.loadingInitialData;
    notifyListeners();

    try {
      _producerExperiences = await _producerExperienceRepository.getAll();
      _producerExperiences.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

      _seedCategories = await _seedCategoryRepository.getAll();
      _seedCategories.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

      _irrigationWaterSources = await _irrigationWaterSourceRepository.getAll();
      _status = SowingQuestionsStatusEnum.loaded;
    } catch (e) {
      debugPrint('Error loading catalogs: $e');
      _status = SowingQuestionsStatusEnum.error;
    } finally {
      notifyListeners();
    }
  }
}
