import 'dart:async';

import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/crop_favorite_section_enum.dart';
import 'package:v3_climatica_app/core/enums/library_activity_type_enum.dart';
import 'package:v3_climatica_app/core/enums/livestock_section_enum.dart';
import 'package:v3_climatica_app/core/enums/order_enum.dart';
import 'package:v3_climatica_app/core/providers/favorite_provider.dart';
import 'package:v3_climatica_app/domain/models/crop_disease_crop_model.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/disease_crop_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_classification_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_model.dart';
import 'package:v3_climatica_app/domain/models/gender_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_characteristic_type_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/models/measurement_unit_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_classification_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_control_type_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_classification_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_pasture_use_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_use_model.dart';
import 'package:v3_climatica_app/domain/models/pest_crop_model.dart';
import 'package:v3_climatica_app/domain/models/pest_model.dart';
import 'package:v3_climatica_app/domain/models/purpose_model.dart';
import 'package:v3_climatica_app/domain/models/stage_model.dart';
import 'package:v3_climatica_app/domain/services/crop_disease_crop_service.dart';
import 'package:v3_climatica_app/domain/services/crop_service.dart';
import 'package:v3_climatica_app/domain/services/disease_crop_file_service.dart';
import 'package:v3_climatica_app/domain/services/disease_crop_service.dart';
import 'package:v3_climatica_app/domain/services/disease_livestock_classification_service.dart';
import 'package:v3_climatica_app/domain/services/disease_livestock_service.dart';
import 'package:v3_climatica_app/domain/services/gender_service.dart';
import 'package:v3_climatica_app/domain/services/livestock_characteristic_type_service.dart';
import 'package:v3_climatica_app/domain/services/livestock_service.dart';
import 'package:v3_climatica_app/domain/services/measurement_unit_service.dart';
import 'package:v3_climatica_app/domain/services/parasite_livestock_classification_service.dart';
import 'package:v3_climatica_app/domain/services/parasite_livestock_control_type_service.dart';
import 'package:v3_climatica_app/domain/services/parasite_livestock_service.dart';
import 'package:v3_climatica_app/domain/services/pasture_classification_service.dart';
import 'package:v3_climatica_app/domain/services/pasture_pasture_use_service.dart';
import 'package:v3_climatica_app/domain/services/pasture_service.dart';
import 'package:v3_climatica_app/domain/services/pasture_use_service.dart';
import 'package:v3_climatica_app/domain/services/pest_crop_service.dart';
import 'package:v3_climatica_app/domain/services/pest_file_service.dart';
import 'package:v3_climatica_app/domain/services/pest_service.dart';
import 'package:v3_climatica_app/domain/services/purpose_service.dart';
import 'package:v3_climatica_app/domain/services/stage_service.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/presentation/shared/models/library_card_model.dart';

enum LibraryStateEnum { idle, loadingInitialData, loading, loaded, processing, error }

class LibraryProvider extends ChangeNotifier {
  LibraryActivityTypeEnum _selectedLibraryActivityTypeEnum = LibraryActivityTypeEnum.crop;
  LivestockSectionEnum _selectedLivestockSection = LivestockSectionEnum.breed;
  CropFavoriteSectionEnum _selectedCropSection = CropFavoriteSectionEnum.pests;
  LibraryStateEnum _status = LibraryStateEnum.idle;
  Timer? _debounceTimer;

  LibraryActivityTypeEnum get selectedLibraryActivityTypeEnum => _selectedLibraryActivityTypeEnum;

  set selectedLibraryActivityTypeEnum(LibraryActivityTypeEnum value) {
    if (_selectedLibraryActivityTypeEnum != value) {
      _selectedLibraryActivityTypeEnum = value;
      resetFilters();
      notifyListeners();
    }
  }

  LivestockSectionEnum get selectedLivestockSection => _selectedLivestockSection;

  set selectedLivestockSection(LivestockSectionEnum value) {
    if (_selectedLivestockSection != value) {
      _selectedLivestockSection = value;
      resetFilters();
      notifyListeners();
    }
  }

  CropFavoriteSectionEnum get selectedCropSection => _selectedCropSection;

  set selectedCropSection(CropFavoriteSectionEnum value) {
    if (_selectedCropSection != value) {
      _selectedCropSection = value;
      resetFilters();
      notifyListeners();
    }
  }

  // Services
  final _purposeService = locator<PurposeService>();
  final _livestockService = locator<LivestockService>();
  final _pestService = locator<PestService>();
  final _pestFileService = locator<PestFileService>();
  final _pestCropService = locator<PestCropService>();
  final _cropService = locator<CropService>();
  final _diseaseCropService = locator<DiseaseCropService>();
  final _diseaseCropFileService = locator<DiseaseCropFileService>();
  final _cropDiseaseCropService = locator<CropDiseaseCropService>();
  final mainProvider = locator<MainProvider>();
  final favoriteProvider = locator<FavoriteProvider>();
  final _measurementUnitsService = locator<MeasurementUnitService>();
  final _genderService = locator<GenderService>();
  final _parasiteLivestockService = locator<ParasiteLivestockService>();
  final _diseaseLivestockService = locator<DiseaseLivestockService>();
  final _diseaseLivestockClassificationService = locator<DiseaseLivestockClassificationService>();
  final _livestockCharacteristicTypeService = locator<LivestockCharacteristicTypeService>();
  final _stageService = locator<StageService>();
  final _parasiteLivestockClassificationService = locator<ParasiteLivestockClassificationService>();
  final _parasiteLivestockControlTypeService = locator<ParasiteLivestockControlTypeService>();
  final _pastureService = locator<PastureService>();
  final _pastureUseService = locator<PastureUseService>();
  final _pastureClassificationService = locator<PastureClassificationService>();
  final _pasturePastureUseService = locator<PasturePastureUseService>();

  LibraryProvider() {
    favoriteProvider.addListener(_onFavoritesChanged);
  }

  @override
  void dispose() {
    favoriteProvider.removeListener(_onFavoritesChanged);
    super.dispose();
  }

  void _onFavoritesChanged() {
    _applyFiltersSync();
    notifyListeners();
  }

  // Data Lists
  // Purpose
  List<PurposeModel> _purposes = [];

  // Measurement Unit
  List<MeasurementUnitModel> _measurementUnits = [];

  // Gender
  List<GenderModel> _genders = [];

  // Livestock
  List<LivestockModel> _allLivestock = [];
  List<LivestockModel> _filteredLivestock = [];
  List<LivestockCharacteristicTypeModel> _livestockCharacteristicTypes = [];

  // Stage
  List<StageModel> _stages = [];

  // Pest
  List<PestModel> _allPests = [];
  List<PestModel> _filteredPests = [];
  List<PestCropModel> _pestCrops = [];

  // Disease
  List<DiseaseCropModel> _allDiseaseCrops = [];
  List<DiseaseCropModel> _filteredDiseases = [];
  List<DiseaseLivestockModel> _diseaseLivestock = [];
  List<DiseaseLivestockClassificationModel> _diseaseLivestockClassifications = [];

  // Crop
  List<CropDiseaseCropModel> _cropsDiseaseCrops = [];
  List<CropModel> _crops = [];
  List<CropModel> _plantedCrops = [];

  // Parasite
  List<ParasiteLivestockModel> _parasiteLivestock = [];
  List<ParasiteLivestockControlTypeModel> _parasiteLivestockControltypes = [];
  List<ParasiteLivestockClassificationModel> _parasiteLivestockClassifications = [];

  // Pasture
  List<PastureModel> _pastures = [];
  List<PastureModel> _filteredPastures = []; // NUEVO: Lista filtrada de pastos
  List<PastureUseModel> _pastureUses = [];
  List<PastureClassificationModel> _pastureClassifications = [];
  List<PasturePastureUseModel> _pasturePastureUses = [];

  // Filters & State
  int? _selectedPurposeId;
  int? _selectedPastureClassificationId;
  String _searchQuery = '';
  OrderEnum _currentOrder = OrderEnum.asc;
  OrderEnum livestockOrder = OrderEnum.asc;
  OrderEnum pastureOrder = OrderEnum.asc;

  // Getters
  LibraryStateEnum get status => _status;

  List<PurposeModel> get purposes => _purposes;

  List<MeasurementUnitModel> get measurementUnits => _measurementUnits;

  List<LivestockCharacteristicTypeModel> get livestockCharacteristicTypes =>
      _livestockCharacteristicTypes;

  List<GenderModel> get genders => _genders;

  List<MeasurementUnitModel> get measurementUnit => _measurementUnits;

  List<LivestockModel> get livestock => _allLivestock;

  List<ParasiteLivestockModel> get parasiteLivestock => _parasiteLivestock;

  List<DiseaseLivestockModel> get diseaseLivestock => _diseaseLivestock;

  List<PastureModel> get pastures => _pastures;

  List<PastureModel> get filteredPastures => _filteredPastures;

  List<PastureClassificationModel> get pastureClassifications => _pastureClassifications;

  List<PastureUseModel> get pastureUses => _pastureUses;

  List<PasturePastureUseModel> get pasturePastureUses => _pasturePastureUses;

  List<LivestockModel> get filteredLivestock => _filteredLivestock;

  List<PestModel> get pests => _filteredPests;

  List<DiseaseCropModel> get diseases => _filteredDiseases;

  List<CropModel> get plantedCrops => _plantedCrops;

  List<StageModel> get stages => _stages;

  int? get selectedPurposeId => _selectedPurposeId;

  int? get selectedPastureClassificationId => _selectedPastureClassificationId;

  String get searchQuery => _searchQuery;

  OrderEnum get currentOrder => _currentOrder;

  List<ParasiteLivestockClassificationModel> get parasiteLivestockClassifications =>
      _parasiteLivestockClassifications;

  List<ParasiteLivestockControlTypeModel> get parasiteLivestockControlTypes =>
      _parasiteLivestockControltypes;

  // Methods
  Future<void> fetchInitialData({bool forceRefresh = false}) async {
    _status = LibraryStateEnum.loadingInitialData;
    notifyListeners();

    try {
      await Future.wait([
        _loadStages(),
        _loadPurposes(),
        _loadMeasurementUnits(),
        _loadGenders(),
        _loadLivestockCharacteristicTypes(),
        _loadLivestock(),
        _loadParasiteLivestock(),
        _loadDiseaseLivestock(),
        _loadCrops(),
        _loadPlantedCrops(),
        _loadPests(),
        _loadPestCrops(),
        _loadPestFiles(),
        _loadDiseaseCrops(),
        _loadCropDiseaseCrops(),
        _loadDiseaseCropFiles(),
        _loadParasiteLivestockClassifications(),
        _loadParasiteLivestockControlTypes(),
        favoriteProvider.loadAllFavorites(),
        _loadDiseaseLivestockClassifications(),
        _loadPastureClassifications(),
        _loadPasturePastureUses(),
        _loadPastureUses(),
        _loadPastures(),
      ]);

      await Future.microtask(() => _applyFiltersSync());
      _status = LibraryStateEnum.loaded;
    } catch (error) {
      _status = LibraryStateEnum.error;
      rethrow;
    } finally {
      notifyListeners();
    }
  }

  // Loaders
  Future<void> _loadStages() async => _stages = await _stageService.loadStages();

  Future<void> _loadPurposes() async => _purposes = await _purposeService.loadPurposes();

  Future<void> _loadMeasurementUnits() async =>
      _measurementUnits = await _measurementUnitsService.loadMeasurementUnits();

  Future<void> _loadGenders() async => _genders = await _genderService.loadGenders();

  Future<void> _loadLivestock() async => _allLivestock = await _livestockService.loadLivestock();

  Future<void> _loadLivestockCharacteristicTypes() async => _livestockCharacteristicTypes =
      await _livestockCharacteristicTypeService.loadLivestockCharacteristicTypes();

  Future<void> _loadParasiteLivestock() async =>
      _parasiteLivestock = await _parasiteLivestockService.loadParasiteLivestock();

  Future<void> _loadDiseaseLivestock() async =>
      _diseaseLivestock = await _diseaseLivestockService.loadDiseaseLivestock();

  Future<void> _loadCrops() async => _crops = await _cropService.loadCrop();

  Future<void> _loadPlantedCrops() async {
    _plantedCrops = await _cropService.loadPlantedCrops();
  }

  Future<void> _loadPests() async => _allPests = await _pestService.loadPests();

  Future<void> _loadPestFiles() async => await _pestFileService.loadPestFiles();

  Future<void> _loadPestCrops() async => _pestCrops = await _pestCropService.loadPestCrops();

  Future<void> _loadDiseaseCrops() async =>
      _allDiseaseCrops = await _diseaseCropService.loadDiseaseCrops();

  Future<void> _loadDiseaseCropFiles() async =>
      await _diseaseCropFileService.loadDiseaseCropFiles();

  Future<void> _loadCropDiseaseCrops() async =>
      _cropsDiseaseCrops = await _cropDiseaseCropService.loadCropDiseaseCrops();

  Future<void> _loadParasiteLivestockClassifications() async => _parasiteLivestockClassifications =
      await _parasiteLivestockClassificationService.loadParasiteLivestockClassifications();

  Future<void> _loadParasiteLivestockControlTypes() async => _parasiteLivestockControltypes =
      await _parasiteLivestockControlTypeService.loadParasiteLivestockControlTypes();

  Future<void> _loadDiseaseLivestockClassifications() async => _diseaseLivestockClassifications =
      await _diseaseLivestockClassificationService.loadDiseaseLivestockClassifications();

  Future<void> _loadPastures() async => _pastures = await _pastureService.loadPasture();

  Future<void> _loadPastureClassifications() async =>
      _pastureClassifications = await _pastureClassificationService.loadPastureClassifications();

  Future<void> _loadPastureUses() async =>
      _pastureUses = await _pastureUseService.loadPastureUses();

  Future<void> _loadPasturePastureUses() async =>
      _pasturePastureUses = await _pasturePastureUseService.loadPasturePastureUses();

  // Search & Filter Actions
  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    _triggerFilterUpdate();
  }

  void setPurposeFilter(int? purposeId) {
    _selectedPurposeId = (_selectedPurposeId == purposeId) ? null : purposeId;
    _triggerFilterUpdate();
  }

  void setPastureClassificationFilter(int? pastureClassificationId) {
    print(_selectedPastureClassificationId == pastureClassificationId);
    _selectedPastureClassificationId = (_selectedPastureClassificationId == pastureClassificationId)
        ? null
        : pastureClassificationId;
    _triggerFilterUpdate();
  }

  void setOrder(OrderEnum order) {
    if (_currentOrder == order) return;
    _currentOrder = order;
    _triggerFilterUpdate();
  }

  void setPastureOrder(OrderEnum order) {
    if (pastureOrder == order) return;
    pastureOrder = order;
    _triggerFilterUpdate();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedPurposeId = null;
    _selectedPastureClassificationId = null;
    _currentOrder = OrderEnum.asc;
    pastureOrder = OrderEnum.asc;
    mainProvider.searchBarController.clear();
    _applyFiltersSync();
  }

  Future<void> _triggerFilterUpdate() async {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();

    _status = LibraryStateEnum.processing;
    notifyListeners();

    _debounceTimer = Timer(const Duration(milliseconds: 300), () async {
      await Future.microtask(() => _applyFiltersSync());

      _status = LibraryStateEnum.loaded;
      notifyListeners();
    });
  }

  void _applyFiltersSync() {
    _applyLivestockFilters();
    _applyPestFilters();
    _applyDiseaseCropFilters();
    _applyPastureFilters();
  }

  void _applyLivestockFilters() {
    List<LivestockModel> temp = List.from(livestock);
    if (_selectedPurposeId != null) {
      temp = temp.where((element) => element.purposeId == _selectedPurposeId).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final queryLower = _searchQuery.toLowerCase();
      temp = temp.where((element) {
        final name = element.name.toLowerCase();
        final code = element.code?.toLowerCase() ?? '';
        return name.contains(queryLower) || code.contains(queryLower);
      }).toList();
    }
    temp.sort((a, b) {
      final nameA = a.name.toLowerCase();
      final nameB = b.name.toLowerCase();
      return _currentOrder == OrderEnum.asc ? nameA.compareTo(nameB) : nameB.compareTo(nameA);
    });
    _filteredLivestock = temp;
  }

  void _applyPastureFilters() {
    List<PastureModel> temp = List.from(pastures);

    if (_selectedPastureClassificationId != null) {
      temp = temp
          .where((element) => element.pastureClassificationId == _selectedPastureClassificationId)
          .toList();
    }

    if (_searchQuery.isNotEmpty) {
      final queryLower = _searchQuery.toLowerCase();
      temp = temp.where((element) {
        final name = element.name.toLowerCase();
        final scientificallyName = element.scientificallyName.toLowerCase();
        return name.contains(queryLower) || scientificallyName.contains(queryLower);
      }).toList();
    }

    temp.sort((a, b) {
      final nameA = a.name.toLowerCase();
      final nameB = b.name.toLowerCase();
      return pastureOrder == OrderEnum.asc ? nameA.compareTo(nameB) : nameB.compareTo(nameA);
    });

    _filteredPastures = temp;
  }

  void _applyPestFilters() {
    List<PestModel> temp = List.from(_allPests);
    if (_selectedLibraryActivityTypeEnum == LibraryActivityTypeEnum.crop) {
      temp = temp
          .where((element) => favoriteProvider.favoritePestIds.contains(element.pestId))
          .toList();
    }
    if (_searchQuery.isNotEmpty) {
      final queryLower = _searchQuery.toLowerCase();
      temp = temp.where((element) {
        final name = element.name.toLowerCase();
        final scientificallyName = element.scientificallyName.toLowerCase();
        return name.contains(queryLower) || scientificallyName.contains(queryLower);
      }).toList();
    }
    temp.sort((a, b) {
      final nameA = a.name.toLowerCase();
      final nameB = b.name.toLowerCase();
      return _currentOrder == OrderEnum.asc ? nameA.compareTo(nameB) : nameB.compareTo(nameA);
    });
    _filteredPests = temp;
  }

  void _applyDiseaseCropFilters() {
    List<DiseaseCropModel> temp = List.from(_allDiseaseCrops);
    if (_selectedLibraryActivityTypeEnum == LibraryActivityTypeEnum.crop) {
      temp = temp
          .where(
            (element) => favoriteProvider.favoriteDiseaseCropIds.contains(element.diseaseCropId),
          )
          .toList();
    }
    if (_searchQuery.isNotEmpty) {
      final queryLower = _searchQuery.toLowerCase();
      temp = temp.where((element) {
        final name = element.name.toLowerCase();
        final scientificallyName = element.scientificallyName.toLowerCase();
        return name.contains(queryLower) || scientificallyName.contains(queryLower);
      }).toList();
    }
    temp.sort((a, b) {
      final nameA = a.name.toLowerCase();
      final nameB = b.name.toLowerCase();
      return _currentOrder == OrderEnum.asc ? nameA.compareTo(nameB) : nameB.compareTo(nameA);
    });
    _filteredDiseases = temp;
  }

  List<LibraryCardModel> buildLivestockCards(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return filteredLivestock.map((item) {
      return LibraryCardModel(
        id: item.livestockId,
        title: item.name,
        imageUrl: item.thumbnail ?? '',
        isFavorite: favoriteProvider.isLivestockFavorite(item.livestockId),
        upsertFavorite: (value) async {
          try {
            await favoriteProvider.toggleUserLivestockFavorite(value);
          } catch (error) {
            _showError();
          }
        },
        description: '${l10n.libraryLivestockPurposeLabel}: ${getPurposeNameById(item.purposeId)}',
      );
    }).toList();
  }

  List<LibraryCardModel> buildPestCards(BuildContext context, {int? cropId}) {
    final l10n = AppLocalizations.of(context)!;

    List<PestModel> pestsToRender;
    if (cropId != null) {
      pestsToRender = getPestsForCrop(cropId);
    } else {
      pestsToRender = pests;
    }

    return pestsToRender.map((pest) {
      final affectedCropsNames = getPestCropsByPestId(
        pest.pestId,
      ).map((pc) => getCropByCropId(pc.cropId).name).join(', ');

      return LibraryCardModel(
        id: pest.pestId,
        title: pest.name,
        imageUrl: pest.thumbnail ?? '',
        isFavorite: favoriteProvider.isPestFavorite(pest.pestId),
        upsertFavorite: (value) async {
          try {
            await favoriteProvider.toggleUserPestFavorite(value);
          } catch (error) {
            _showError();
          }
        },
        description: '${l10n.libraryAffectedCropsLabel} $affectedCropsNames',
      );
    }).toList();
  }

  List<LibraryCardModel> buildDiseaseCards(BuildContext context, {int? cropId}) {
    final l10n = AppLocalizations.of(context)!;

    List<DiseaseCropModel> diseasesToRender;
    if (cropId != null) {
      diseasesToRender = getDiseasesForCrop(cropId);
    } else {
      diseasesToRender = diseases;
    }

    return diseasesToRender.map((disease) {
      final affectedCropsNames = getCropDiseaseCropByDiseaseCropId(
        disease.diseaseCropId,
      ).map((cdc) => getCropByCropId(cdc.cropId).name).join(', ');

      return LibraryCardModel(
        id: disease.diseaseCropId,
        title: disease.name,
        imageUrl: disease.thumbnail ?? '',
        isFavorite: favoriteProvider.isDiseaseFavorite(disease.diseaseCropId),
        upsertFavorite: (value) async {
          try {
            await favoriteProvider.toggleUserDiseaseCropFavorite(value);
          } catch (error) {
            _showError();
          }
        },
        description: '${l10n.libraryAffectedCropsLabel} $affectedCropsNames',
      );
    }).toList();
  }

  List<LibraryCardModel> buildPastureCards(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pastureToRender = filteredPastures;

    return pastureToRender.map((pasture) {
      final pastureUses = pasturePastureUses
          .where((pPU) => pPU.pastureId == pasture.pastureId)
          .map(
            (pPU) => this.pastureUses.firstWhere((pU) => pU.pastureUseId == pPU.pastureUseId).name,
          )
          .join(', ');

      return LibraryCardModel(
        id: pasture.pastureId,
        title: pasture.name,
        imageUrl: pasture.thumbnail ?? '',
        isFavorite: false,
        upsertFavorite: (value) {},
        description: pasture.scientificallyName,
        footer: pastureUses.isNotEmpty ? '${l10n.libraryPastureUseLabel}: $pastureUses.' : null,
      );
    }).toList();
  }

  void _showError() {
    _status = LibraryStateEnum.error;
    notifyListeners();
  }

  // Helpers
  String getPurposeNameById(int purposeId) => _purposes
      .firstWhere(
        (e) => e.purposeId == purposeId,
        orElse: () => PurposeModel(purposeId: 0, name: '', status: false),
      )
      .name;

  List<PestModel> getPestsForCrop(int cropId) {
    final pestIds = _pestCrops.where((pc) => pc.cropId == cropId).map((pc) => pc.pestId).toSet();
    List<PestModel> temp = _allPests.where((p) => pestIds.contains(p.pestId)).toList();

    if (_searchQuery.isNotEmpty) {
      final queryLower = _searchQuery.toLowerCase();
      temp = temp.where((element) {
        final name = element.name.toLowerCase();
        final scientificallyName = element.scientificallyName.toLowerCase();
        return name.contains(queryLower) || scientificallyName.contains(queryLower);
      }).toList();
    }

    temp.sort((a, b) {
      final nameA = a.name.toLowerCase();
      final nameB = b.name.toLowerCase();
      return _currentOrder == OrderEnum.asc ? nameA.compareTo(nameB) : nameB.compareTo(nameA);
    });

    return temp;
  }

  List<DiseaseCropModel> getDiseasesForCrop(int cropId) {
    final diseaseIds = _cropsDiseaseCrops
        .where((cdc) => cdc.cropId == cropId)
        .map((cdc) => cdc.diseaseCropId)
        .toSet();
    List<DiseaseCropModel> temp = _allDiseaseCrops
        .where((d) => diseaseIds.contains(d.diseaseCropId))
        .toList();

    if (_searchQuery.isNotEmpty) {
      final queryLower = _searchQuery.toLowerCase();
      temp = temp.where((element) {
        final name = element.name.toLowerCase();
        final scientificallyName = element.scientificallyName.toLowerCase();
        return name.contains(queryLower) || scientificallyName.contains(queryLower);
      }).toList();
    }

    temp.sort((a, b) {
      final nameA = a.name.toLowerCase();
      final nameB = b.name.toLowerCase();
      return _currentOrder == OrderEnum.asc ? nameA.compareTo(nameB) : nameB.compareTo(nameA);
    });

    return temp;
  }

  List<PestCropModel> getPestCropsByPestId(int pestId) =>
      _pestCrops.where((c) => c.pestId == pestId).toList();

  List<CropDiseaseCropModel> getCropDiseaseCropByDiseaseCropId(int diseaseCropId) =>
      _cropsDiseaseCrops.where((c) => c.diseaseCropId == diseaseCropId).toList();

  CropModel getCropByCropId(int cropId) => _crops.firstWhere((c) => c.cropId == cropId);

  void setSearchBarHintText(String hintText) {
    if (mainProvider.searchBarHintText != hintText) {
      mainProvider.setSearchBarHintText(hintText);
    }
  }

  String buildCropFavoriteSectionLabel(CropFavoriteSectionEnum cfs, AppLocalizations l10n) {
    switch (cfs) {
      case CropFavoriteSectionEnum.pests:
        return l10n.libraryCropPestTabLabel;
      case CropFavoriteSectionEnum.diseases:
        return l10n.libraryCropDiseaseTabLabel;
    }
  }

  String buildLibraryTypeLabel(LibraryActivityTypeEnum type, AppLocalizations l10n) {
    switch (type) {
      case LibraryActivityTypeEnum.crop:
        return l10n.libraryCropTabLabel;
      case LibraryActivityTypeEnum.livestock:
        return l10n.libraryLivestockTabLabel;
    }
  }

  String buildLivestockSectionLabel(LivestockSectionEnum livestockSection, AppLocalizations l10n) {
    switch (livestockSection) {
      case LivestockSectionEnum.breed:
        return l10n.libraryLivestockBreedTabLabel;
      case LivestockSectionEnum.pastures:
        return l10n.libraryLivestockPastureTabLabel;
      case LivestockSectionEnum.parasites:
        return l10n.libraryLivestockParasiteTabLabel;
      case LivestockSectionEnum.diseases:
        return l10n.libraryLivestockDiseaseTabLabel;
    }
  }

  String buildLivestockSectionIcon(LivestockSectionEnum livestockSection) {
    switch (livestockSection) {
      case LivestockSectionEnum.breed:
        return AppIcons.breed;
      case LivestockSectionEnum.pastures:
        return AppIcons.pasture;
      case LivestockSectionEnum.parasites:
        return AppIcons.parasite;
      case LivestockSectionEnum.diseases:
        return AppIcons.disease;
    }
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
}
