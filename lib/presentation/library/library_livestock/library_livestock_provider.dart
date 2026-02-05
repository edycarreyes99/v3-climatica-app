import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/library_livestock_info_type_enum.dart';
import 'package:v3_climatica_app/core/enums/order_enum.dart';
import 'package:v3_climatica_app/core/enums/technology_level_enum.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_classification_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_file_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_prevention_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_symptom_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_transmission_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_treatment_model.dart';
import 'package:v3_climatica_app/domain/models/gender_model.dart';
import 'package:v3_climatica_app/domain/models/library_disease_livestock_model.dart';
import 'package:v3_climatica_app/domain/models/library_livestock_model.dart';
import 'package:v3_climatica_app/domain/models/library_parasite_livestock_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_birth_weight_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_characteristic_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_characteristic_type_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_file_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_management_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_productivity_model.dart';
import 'package:v3_climatica_app/domain/models/measurement_unit_model.dart';
import 'package:v3_climatica_app/domain/models/management_type_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_file_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_classification_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_control_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_control_type_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_damage_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_model.dart';
import 'package:v3_climatica_app/domain/models/purpose_model.dart';
import 'package:v3_climatica_app/domain/models/technology_level_model.dart';
import 'package:v3_climatica_app/domain/services/disease_livestock_service.dart';
import 'package:v3_climatica_app/domain/services/gender_service.dart';
import 'package:v3_climatica_app/domain/services/livestock_characteristic_type_service.dart';
import 'package:v3_climatica_app/domain/services/livestock_service.dart';
import 'package:v3_climatica_app/domain/services/management_type_service.dart';
import 'package:v3_climatica_app/domain/services/measurement_unit_service.dart';
import 'package:v3_climatica_app/domain/services/parasite_livestock_classification_service.dart';
import 'package:v3_climatica_app/domain/services/parasite_livestock_control_type_service.dart';
import 'package:v3_climatica_app/domain/services/parasite_livestock_service.dart';
import 'package:v3_climatica_app/domain/services/purpose_service.dart';
import 'package:v3_climatica_app/domain/services/technology_level_service.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/core/providers/favorite_provider.dart';
import 'package:v3_climatica_app/presentation/library/library_provider.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/presentation/library/models/library_image_model.dart';

enum LibraryLivestockEnum { idle, loadingInitialData, loading, loaded, processing, error }

class LibraryLivestockProvider extends ChangeNotifier {
  final _mainProvider = locator<MainProvider>();
  final _favoriteProvider = locator<FavoriteProvider>();
  final _managementTypeService = locator<ManagementTypeService>();
  final _technologyLevelService = locator<TechnologyLevelService>();
  final _diseaseLivestockService = locator<DiseaseLivestockService>();
  final _parasiteLivestockService = locator<ParasiteLivestockService>();
  final _livestockService = locator<LivestockService>();
  final _purposeService = locator<PurposeService>();
  final _measurementUnitService = locator<MeasurementUnitService>();
  final _livestockCharacteristicTypeService = locator<LivestockCharacteristicTypeService>();
  final _genderService = locator<GenderService>();
  final _parasiteLivestockClassificationService = locator<ParasiteLivestockClassificationService>();
  final _parasiteLivestockControlTypeService = locator<ParasiteLivestockControlTypeService>();

  int livestockId = 0;
  LivestockModel? selectedLivestock;
  String livestockName = '';

  LibraryLivestockEnum _status = LibraryLivestockEnum.idle;

  // Data Lists
  List<GenderModel> _genders = [];
  List<LivestockBirthWeightModel> _livestockBirthWeights = [];
  List<LivestockCharacteristicModel> _livestockCharacteristics = [];
  List<LivestockCharacteristicTypeModel> _livestockCharacteristicTypes = [];
  List<LivestockFileModel> _livestockFiles = [];
  List<LivestockManagementModel> _livestockManagements = [];
  List<LivestockProductivityModel> _livestockProductivity = [];
  List<ManagementTypeModel> _managementTypes = [];
  List<TechnologyLevelModel> _technologyLevels = [];
  List<PurposeModel> _purposes = [];
  List<MeasurementUnitModel> _measurementUnits = [];

  List<ParasiteFileModel> _parasiteFiles = [];
  List<ParasiteLivestockModel> _parasiteLivestock = [];
  List<ParasiteLivestockClassificationModel> _parasiteLivestockClassifications = [];
  List<ParasiteLivestockControlModel> _parasiteLivestockControls = [];
  List<ParasiteLivestockControlTypeModel> _parasiteLivestockControlTypes = [];
  List<ParasiteLivestockDamageModel> _parasiteLivestockDamages = [];

  List<DiseaseLivestockModel> _diseaseLivestock = [];
  List<DiseaseLivestockClassificationModel> _diseaseLivestockClassifications = [];
  List<DiseaseLivestockFileModel> _diseaseLivestockFiles = [];
  List<DiseaseLivestockPreventionModel> _diseaseLivestockPreventions = [];
  List<DiseaseLivestockSymptomModel> _diseaseLivestockSymptoms = [];
  List<DiseaseLivestockTransmissionModel> _diseaseLivestockTransmissions = [];
  List<DiseaseLivestockTreatmentModel> _diseaseLivestockTreatments = [];

  // Filtered Data
  List<LivestockManagementModel> _filteredManagements = [];
  List<ParasiteLivestockModel> _filteredParasites = [];
  List<DiseaseLivestockModel> _filteredDiseases = [];

  // State & Filters
  LibraryLivestockEnum get status => _status;
  String _searchQuery = '';
  OrderEnum _currentOrder = OrderEnum.asc;

  LibraryLivestockInfoTypeEnum selectedLibraryLivestockInfoTypeEnum =
      LibraryLivestockInfoTypeEnum.description;

  bool showInfoTypeTabs = true;

  int selectedTechnologyLevel = TechnologyLevelEnum.technified.value;

  // Getters
  List<GenderModel> get genders => _genders;

  List<LivestockBirthWeightModel> get birthWeights => _livestockBirthWeights;

  List<LivestockCharacteristicModel> get characteristics => _livestockCharacteristics;

  List<LivestockCharacteristicTypeModel> get characteristicTypes => _livestockCharacteristicTypes;

  List<LivestockFileModel> get livestockFiles => _livestockFiles;

  List<LivestockManagementModel> get managements => _filteredManagements;

  List<LivestockProductivityModel> get productivity => _livestockProductivity;

  List<ManagementTypeModel> get managementTypes => _managementTypes;

  List<TechnologyLevelModel> get technologyLevels => _technologyLevels;

  List<PurposeModel> get purposes => _purposes;

  List<ParasiteFileModel> get parasiteFiles => _parasiteFiles;

  List<ParasiteLivestockModel> get parasiteLivestock => _filteredParasites;

  List<ParasiteLivestockClassificationModel> get parasiteLivestockClassifications =>
      _parasiteLivestockClassifications;

  List<ParasiteLivestockControlModel> get parasiteLivestockControls => _parasiteLivestockControls;

  List<ParasiteLivestockControlTypeModel> get parasiteLivestockControlTypes =>
      _parasiteLivestockControlTypes;

  List<ParasiteLivestockDamageModel> get parasiteLivestockDamages => _parasiteLivestockDamages;

  List<DiseaseLivestockModel> get diseaseLivestock => _filteredDiseases;

  List<DiseaseLivestockClassificationModel> get diseaseLivestockClassifications =>
      _diseaseLivestockClassifications;

  List<DiseaseLivestockFileModel> get diseaseLivestockFiles => _diseaseLivestockFiles;

  List<DiseaseLivestockPreventionModel> get diseaseLivestockPreventions =>
      _diseaseLivestockPreventions;

  List<DiseaseLivestockSymptomModel> get diseaseLivestockSymptoms => _diseaseLivestockSymptoms;

  List<DiseaseLivestockTransmissionModel> get diseaseLivestockTransmissions =>
      _diseaseLivestockTransmissions;

  List<DiseaseLivestockTreatmentModel> get diseaseLivestockTreatments =>
      _diseaseLivestockTreatments;

  MainProvider get mainProvider => _mainProvider;

  LibraryLivestockProvider() {
    _favoriteProvider.addListener(_onFavoritesChanged);
  }

  @override
  void dispose() {
    _favoriteProvider.removeListener(_onFavoritesChanged);
    super.dispose();
  }

  void _onFavoritesChanged() {
    _applyFiltersSync();
    notifyListeners();
  }

  Future<void> fetchInitialData() async {
    _status = LibraryLivestockEnum.loadingInitialData;
    notifyListeners();

    try {
      final results = await Future.wait([
        _managementTypeService.loadManagementTypes(), // 0
        _technologyLevelService.loadTechnologyLevels(), // 1
        _livestockService.loadLibraryLivestock(livestockId), // 2
        _parasiteLivestockService.loadLibraryParasites(), // 3
        _diseaseLivestockService.loadLibraryDiseases(), // 4
        _favoriteProvider.loadAllFavorites(), // 5
        _purposeService.loadPurposes(), // 6
        _measurementUnitService.loadMeasurementUnits(), // 7
        _genderService.loadGenders(), // 8
        _livestockCharacteristicTypeService.loadLivestockCharacteristicTypes(), // 9
        _parasiteLivestockClassificationService.loadParasiteLivestockClassifications(), // 10
        _parasiteLivestockControlTypeService.loadParasiteLivestockControlTypes(), // 11
        _diseaseLivestockService.loadDiseaseLivestock(), // 12
        _parasiteLivestockService.loadParasiteLivestock() // 13
      ]);

      _purposes = results[6] as List<PurposeModel>;
      _measurementUnits = results[7] as List<MeasurementUnitModel>;
      _genders = results[8] as List<GenderModel>;
      _livestockCharacteristicTypes = results[9] as List<LivestockCharacteristicTypeModel>;

      // 0
      _managementTypes = results[0] as List<ManagementTypeModel>;

      // 1
      _technologyLevels = results[1] as List<TechnologyLevelModel>;

      LibraryLivestockModel libraryLivestockModel = results[2] as LibraryLivestockModel;

      // 2
      selectedLivestock = libraryLivestockModel.livestockModel;
      _livestockBirthWeights = libraryLivestockModel.birthWeights;
      _livestockCharacteristics = libraryLivestockModel.livestockCharacteristics;
      _livestockFiles = libraryLivestockModel.livestockFiles;
      _livestockManagements = libraryLivestockModel.livestockManagements;
      _livestockProductivity = libraryLivestockModel.livestockProductivity;

      LibraryParasiteLivestockModel libraryParasiteLivestockModel =
          results[3] as LibraryParasiteLivestockModel;

      // 3
      _parasiteLivestock = results[13] as List<ParasiteLivestockModel>;
      _parasiteFiles = libraryParasiteLivestockModel.parasiteFiles;
      _parasiteLivestockClassifications = results[10] as List<ParasiteLivestockClassificationModel>;
      _parasiteLivestockControls = libraryParasiteLivestockModel.parasiteLivestockControls;
      _parasiteLivestockControlTypes = results[11] as List<ParasiteLivestockControlTypeModel>;
      _parasiteLivestockDamages = libraryParasiteLivestockModel.parasiteLivestockDamages;

      LibraryDiseaseLivestockModel libraryDiseaseLivestockModel =
          results[4] as LibraryDiseaseLivestockModel;
      // 4
      _diseaseLivestock = results[12] as List<DiseaseLivestockModel>;
      _diseaseLivestockClassifications =
          libraryDiseaseLivestockModel.diseaseLivestockClassifications;
      _diseaseLivestockFiles = libraryDiseaseLivestockModel.diseaseLivestockFiles;
      _diseaseLivestockPreventions = libraryDiseaseLivestockModel.diseaseLivestockPreventions;
      _diseaseLivestockSymptoms = libraryDiseaseLivestockModel.diseaseLivestockSymptoms;
      _diseaseLivestockTransmissions = libraryDiseaseLivestockModel.diseaseLivestockTransmissions;
      _diseaseLivestockTreatments = libraryDiseaseLivestockModel.diseaseLivestockTreatments;

      _applyFiltersSync();

      _status = LibraryLivestockEnum.loaded;
    } catch (error) {
      print('error $error');
      _status = LibraryLivestockEnum.error;
    } finally {
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    _triggerFilterUpdate();
  }

  void setOrder(OrderEnum order) {
    if (_currentOrder == order) return;
    _currentOrder = order;
    _triggerFilterUpdate();
  }

  Future<void> _triggerFilterUpdate() async {
    _status = LibraryLivestockEnum.processing;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 50));
    _applyFiltersSync();
    _status = LibraryLivestockEnum.loaded;
    notifyListeners();
  }

  void _applyFiltersSync() {
    // Managements
    List<LivestockManagementModel> tempManagements = List.from(_livestockManagements);
    if (_searchQuery.isNotEmpty) {
      final queryLower = _searchQuery.toLowerCase();
      tempManagements = tempManagements.where((element) {
        return element.description.toLowerCase().contains(queryLower);
      }).toList();
    }
    tempManagements.sort((a, b) {
      final descA = a.description.toLowerCase();
      final descB = b.description.toLowerCase();
      return _currentOrder == OrderEnum.asc ? descA.compareTo(descB) : descB.compareTo(descA);
    });
    _filteredManagements = tempManagements;

    // Parasites
    List<ParasiteLivestockModel> tempParasites = List.from(_parasiteLivestock);
    if (_searchQuery.isNotEmpty) {
      final queryLower = _searchQuery.toLowerCase();
      tempParasites = tempParasites.where((element) {
        return element.name.toLowerCase().contains(queryLower) ||
            element.scientificallyName.toLowerCase().contains(queryLower);
      }).toList();
    }
    _filteredParasites = tempParasites;

    // Diseases
    List<DiseaseLivestockModel> tempDiseases = List.from(_diseaseLivestock);
    if (_searchQuery.isNotEmpty) {
      final queryLower = _searchQuery.toLowerCase();
      tempDiseases = tempDiseases.where((element) {
        return element.name.toLowerCase().contains(queryLower) ||
            element.causalAgent.toLowerCase().contains(queryLower);
      }).toList();
    }
    _filteredDiseases = tempDiseases;
  }

  void setSearchBarHintText(String hintText) {
    if (_mainProvider.searchBarHintText != hintText) {
      _mainProvider.setSearchBarHintText(hintText);
    }
  }

  // Helpers
  String? getParasiteImageUrl(int parasiteId) {
    try {
      return _parasiteFiles.firstWhere((f) => f.parasiteId == parasiteId).imageUrl;
    } catch (_) {
      return null;
    }
  }

  String? getDiseaseImageUrl(int diseaseId) {
    try {
      return _diseaseLivestockFiles.firstWhere((f) => f.diseaseLivestockId == diseaseId).imageUrl;
    } catch (_) {
      return null;
    }
  }

  String getGenderName(int genderId) {
    return _genders
        .firstWhere(
          (g) => g.genderId == genderId,
          orElse: () => GenderModel(genderId: 0, name: 'N/A', status: false),
        )
        .name;
  }

  List<LibraryImageModel> buildLivestockImages() {
    try {
      final images = <LibraryImageModel>[];
      livestockFiles.where((lf) => lf.livestockId == livestockId).forEach((lF) {
        images.add(LibraryImageModel(imageUrl: lF.imageUrl));
      });
      return images;
    } catch (error) {
      return List.empty();
    }
  }

  String buildLibraryLivestockInfoTypeLabel(
    LibraryLivestockInfoTypeEnum libraryLivestockInfoType,
    AppLocalizations l10n,
  ) {
    switch (libraryLivestockInfoType) {
      case LibraryLivestockInfoTypeEnum.description:
        return l10n.libraryLivestockDescriptionTabLabel;
      case LibraryLivestockInfoTypeEnum.characteristics:
        return l10n.libraryLivestockCharacteristicsTabLabel;
      case LibraryLivestockInfoTypeEnum.management:
        return l10n.libraryLivestockManagementTabLabel;
    }
  }

  String getPurposeName(int? purposeId) {
    if (purposeId == null) return '';

    return _purposes.firstWhere((p) => p.purposeId == purposeId).name;
  }

  String getMeasurementUnitAbbr(int measurementUnitId) {
    return _measurementUnits
        .firstWhere((mu) => mu.measurementUnitId == measurementUnitId)
        .abbreviation
        .toLowerCase();
  }

  String getParasiteClassificationName(int parasiteLivestockClassificationId) {
    return _parasiteLivestockClassifications
        .firstWhere(
          (plc) => plc.parasiteLivestockClassificationId == parasiteLivestockClassificationId,
        )
        .name;
  }

  String getDiseaseClassificationName(int diseaseLivestockClassificationId) {
    return _diseaseLivestockClassifications
        .firstWhere(
          (dlc) => dlc.diseaseLivestockClassificationId == diseaseLivestockClassificationId,
        )
        .name;
  }

  // Favorite logic (consistent with favorite_provider.dart)
  bool isParasiteFavorite(int parasiteId) => _favoriteProvider.isParasiteLivestockFavorite(parasiteId);

  bool isDiseaseLivestockFavorite(int diseaseId) =>
      _favoriteProvider.isDiseaseLivestockFavorite(diseaseId);

  Future<void> toggleParasiteFavorite(int parasiteId) async {
    await _favoriteProvider.toggleUserParasiteLivestockFavorite(parasiteId);
  }

  Future<void> toggleDiseaseLivestockFavorite(int diseaseId) async {
    await _favoriteProvider.toggleUserDiseaseLivestockFavorite(diseaseId);
  }
}
