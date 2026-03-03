import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/library_livestock_info_type_enum.dart';
import 'package:v3_climatica_app/core/enums/order_enum.dart';
import 'package:v3_climatica_app/core/enums/technology_level_enum.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_classification_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_model.dart';
import 'package:v3_climatica_app/domain/models/gender_model.dart';
import 'package:v3_climatica_app/domain/models/library_livestock_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_birth_weight_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_characteristic_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_characteristic_type_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_file_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_management_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_productivity_model.dart';
import 'package:v3_climatica_app/domain/models/management_type_model.dart';
import 'package:v3_climatica_app/domain/models/measurement_unit_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_classification_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_model.dart';
import 'package:v3_climatica_app/domain/models/purpose_model.dart';
import 'package:v3_climatica_app/domain/models/technology_level_model.dart';
import 'package:v3_climatica_app/domain/services/disease_livestock_classification_service.dart';
import 'package:v3_climatica_app/domain/services/disease_livestock_service.dart';
import 'package:v3_climatica_app/domain/services/gender_service.dart';
import 'package:v3_climatica_app/domain/services/livestock_characteristic_type_service.dart';
import 'package:v3_climatica_app/domain/services/livestock_service.dart';
import 'package:v3_climatica_app/domain/services/management_type_service.dart';
import 'package:v3_climatica_app/domain/services/measurement_unit_service.dart';
import 'package:v3_climatica_app/domain/services/parasite_livestock_classification_service.dart';
import 'package:v3_climatica_app/domain/services/parasite_livestock_service.dart';
import 'package:v3_climatica_app/domain/services/purpose_service.dart';
import 'package:v3_climatica_app/domain/services/technology_level_service.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/models/library_image_model.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';

enum LibraryLivestockEnum {
  idle,
  loadingInitialData,
  loading,
  loaded,
  processing,
  error,
}

class LibraryLivestockProvider extends ChangeNotifier {
  final _mainProvider = locator<MainProvider>();
  final _managementTypeService = locator<ManagementTypeService>();
  final _technologyLevelService = locator<TechnologyLevelService>();
  final _diseaseLivestockService = locator<DiseaseLivestockService>();
  final _diseaseLivestockClassificationService =
      locator<DiseaseLivestockClassificationService>();
  final _parasiteLivestockService = locator<ParasiteLivestockService>();
  final _livestockService = locator<LivestockService>();
  final _purposeService = locator<PurposeService>();
  final _measurementUnitService = locator<MeasurementUnitService>();
  final _livestockCharacteristicTypeService =
      locator<LivestockCharacteristicTypeService>();
  final _genderService = locator<GenderService>();
  final _parasiteLivestockClassificationService =
      locator<ParasiteLivestockClassificationService>();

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

  List<ParasiteLivestockModel> _parasiteLivestock = [];
  List<ParasiteLivestockClassificationModel> _parasiteLivestockClassifications =
      [];

  List<DiseaseLivestockModel> _diseaseLivestock = [];
  List<DiseaseLivestockClassificationModel> _diseaseLivestockClassifications =
      [];

  // State & Filters
  LibraryLivestockEnum get status => _status;
  OrderEnum _currentOrder = OrderEnum.asc;

  LibraryLivestockInfoTypeEnum selectedLibraryLivestockInfoTypeEnum =
      LibraryLivestockInfoTypeEnum.description;

  bool showInfoTypeTabs = true;

  int selectedTechnologyLevel = TechnologyLevelEnum.technified.value;

  // Getters
  List<GenderModel> get genders => _genders;

  List<LivestockBirthWeightModel> get birthWeights => _livestockBirthWeights;

  List<LivestockCharacteristicModel> get characteristics =>
      _livestockCharacteristics;

  List<LivestockCharacteristicTypeModel> get characteristicTypes =>
      _livestockCharacteristicTypes;

  List<LivestockFileModel> get livestockFiles => _livestockFiles;

  List<LivestockManagementModel> get managements => _livestockManagements;

  List<LivestockProductivityModel> get productivity => _livestockProductivity;

  List<ManagementTypeModel> get managementTypes => _managementTypes;

  List<TechnologyLevelModel> get technologyLevels => _technologyLevels;

  List<PurposeModel> get purposes => _purposes;

  List<ParasiteLivestockModel> get parasiteLivestock => _parasiteLivestock;
  List<ParasiteLivestockClassificationModel>
  get parasiteLivestockClassifications => _parasiteLivestockClassifications;

  List<DiseaseLivestockModel> get diseaseLivestock => _diseaseLivestock;
  List<DiseaseLivestockClassificationModel>
  get diseaseLivestockClassifications => _diseaseLivestockClassifications;

  MainProvider get mainProvider => _mainProvider;

  Future<void> fetchInitialData() async {
    _status = LibraryLivestockEnum.loadingInitialData;
    notifyListeners();

    try {
      final results = await Future.wait([
        _livestockService.loadLibraryLivestock(livestockId), // 0
        _managementTypeService.loadManagementTypes(), // 1
        _technologyLevelService.loadTechnologyLevels(), // 2
        _purposeService.loadPurposes(), // 3
        _measurementUnitService.loadMeasurementUnitsWeight(), // 4
        _genderService.loadGenders(), // 5
        _livestockCharacteristicTypeService
            .loadLivestockCharacteristicTypes(), // 6
        _parasiteLivestockClassificationService
            .loadParasiteLivestockClassifications(), // 7
        _diseaseLivestockService.loadDiseaseLivestock(), // 8
        _parasiteLivestockService.loadParasiteLivestock(), // 9
        _diseaseLivestockClassificationService
            .loadDiseaseLivestockClassifications(), // 10
      ]);

      // 0
      final libraryLivestockModel = results[0] as LibraryLivestockModel;
      selectedLivestock = libraryLivestockModel.livestockModel;
      _livestockBirthWeights = libraryLivestockModel.birthWeights;
      _livestockCharacteristics =
          libraryLivestockModel.livestockCharacteristics;
      _livestockFiles = libraryLivestockModel.livestockFiles;
      _livestockManagements = libraryLivestockModel.livestockManagements;
      _livestockProductivity = libraryLivestockModel.livestockProductivity;

      // 1
      _managementTypes = results[1] as List<ManagementTypeModel>;

      // 2
      _technologyLevels = results[2] as List<TechnologyLevelModel>;

      // 3
      _purposes = results[3] as List<PurposeModel>;

      // 4
      _measurementUnits = results[4] as List<MeasurementUnitModel>;

      // 5
      _genders = results[5] as List<GenderModel>;

      // 6
      _livestockCharacteristicTypes =
          results[6] as List<LivestockCharacteristicTypeModel>;

      // 7
      _parasiteLivestockClassifications =
          results[7] as List<ParasiteLivestockClassificationModel>;

      // 8
      _diseaseLivestock = results[8] as List<DiseaseLivestockModel>;

      // 9
      _parasiteLivestock = results[9] as List<ParasiteLivestockModel>;

      // 10
      _diseaseLivestockClassifications =
          results[10] as List<DiseaseLivestockClassificationModel>;

      _status = LibraryLivestockEnum.loaded;
    } catch (error) {
      _status = LibraryLivestockEnum.error;
    } finally {
      notifyListeners();
    }
  }

  void setOrder(OrderEnum order) {
    if (_currentOrder == order) return;
    _currentOrder = order;
  }

  // Helpers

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
        images.add(LibraryImageModel(id: livestockId, imageUrl: lF.imageUrl));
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
          (plc) =>
              plc.parasiteLivestockClassificationId ==
              parasiteLivestockClassificationId,
        )
        .name;
  }

  String getDiseaseClassificationName(int diseaseLivestockClassificationId) {
    return _diseaseLivestockClassifications
        .firstWhere(
          (dlc) =>
              dlc.diseaseLivestockClassificationId ==
              diseaseLivestockClassificationId,
        )
        .name;
  }
}
