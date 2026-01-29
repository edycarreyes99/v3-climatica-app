import 'dart:async';

import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/constants/app_assets.dart';
import 'package:v3_climatica_app/core/enums/crop_favorite_section_enum.dart';
import 'package:v3_climatica_app/core/enums/library_activity_type_enum.dart';
import 'package:v3_climatica_app/core/enums/livestock_section_enum.dart';
import 'package:v3_climatica_app/core/enums/order_enum.dart';
import 'package:v3_climatica_app/data/api/dtos/user_disease_crop_favorite/user_disease_crop_favorite_upsert.dart';
import 'package:v3_climatica_app/data/api/dtos/user_disease_livestock_favorite/user_disease_livestock_favorite_upsert.dart';
import 'package:v3_climatica_app/data/api/dtos/user_livestock_favorite/user_livestock_favorite_upsert.dart';
import 'package:v3_climatica_app/data/api/dtos/user_parasite_livestock_favorite/user_parasite_livestock_favorite_upsert.dart';
import 'package:v3_climatica_app/data/api/dtos/user_pest_favorite/user_pest_favorite_upsert.dart';
import 'package:v3_climatica_app/domain/models/crop_disease_crop_model.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/disease_crop_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_model.dart';
import 'package:v3_climatica_app/domain/models/gender_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_characteristic_type_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/models/measurement_unit_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_classification_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_control_type_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_model.dart';
import 'package:v3_climatica_app/domain/models/pest_crop_model.dart';
import 'package:v3_climatica_app/domain/models/pest_model.dart';
import 'package:v3_climatica_app/domain/models/purpose_model.dart';
import 'package:v3_climatica_app/domain/models/stage_model.dart';
import 'package:v3_climatica_app/domain/services/crop_disease_crop_service.dart';
import 'package:v3_climatica_app/domain/services/crop_service.dart';
import 'package:v3_climatica_app/domain/services/disease_crop_file_service.dart';
import 'package:v3_climatica_app/domain/services/disease_crop_service.dart';
import 'package:v3_climatica_app/domain/services/disease_livestock_service.dart';
import 'package:v3_climatica_app/domain/services/farm_crop_service.dart';
import 'package:v3_climatica_app/domain/services/favorite_service.dart';
import 'package:v3_climatica_app/domain/services/gender_service.dart';
import 'package:v3_climatica_app/domain/services/livestock_characteristic_type_service.dart';
import 'package:v3_climatica_app/domain/services/livestock_service.dart';
import 'package:v3_climatica_app/domain/services/measurement_unit_service.dart';
import 'package:v3_climatica_app/domain/services/parasite_livestock_classification_service.dart';
import 'package:v3_climatica_app/domain/services/parasite_livestock_control_type_service.dart';
import 'package:v3_climatica_app/domain/services/parasite_livestock_service.dart';
import 'package:v3_climatica_app/domain/services/pest_crop_service.dart';
import 'package:v3_climatica_app/domain/services/pest_file_service.dart';
import 'package:v3_climatica_app/domain/services/pest_service.dart';
import 'package:v3_climatica_app/domain/services/purpose_service.dart';
import 'package:v3_climatica_app/domain/services/stage_service.dart';
import 'package:v3_climatica_app/domain/services/user_disease_crop_favorite_service.dart';
import 'package:v3_climatica_app/domain/services/user_disease_livestock_favorite_service.dart';
import 'package:v3_climatica_app/domain/services/user_parasite_livestock_favorite_service.dart';
import 'package:v3_climatica_app/domain/services/user_pest_favorite_service.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/main/main_provider.dart';
import 'package:v3_climatica_app/presentation/shared/models/library_card_model.dart';

enum LibraryStateEnum {
  idle,
  loadingInitialData,
  loading,
  loaded,
  processing,
  error,
}

class LibraryProvider extends ChangeNotifier {
  LibraryActivityTypeEnum _selectedLibraryActivityTypeEnum =
      LibraryActivityTypeEnum.crop;
  LivestockSectionEnum _selectedLivestockSection = LivestockSectionEnum.breed;
  CropFavoriteSectionEnum _selectedCropSection = CropFavoriteSectionEnum.pests;
  LibraryStateEnum _status = LibraryStateEnum.idle;
  Timer? _debounceTimer;

  LibraryActivityTypeEnum get selectedLibraryActivityTypeEnum =>
      _selectedLibraryActivityTypeEnum;

  set selectedLibraryActivityTypeEnum(LibraryActivityTypeEnum value) {
    if (_selectedLibraryActivityTypeEnum != value) {
      _selectedLibraryActivityTypeEnum = value;
      resetFilters();
      notifyListeners();
    }
  }

  LivestockSectionEnum get selectedLivestockSection =>
      _selectedLivestockSection;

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
  final _favoriteService = locator<FavoriteService>();
  final _pestService = locator<PestService>();
  final _pestFileService = locator<PestFileService>();
  final _pestCropService = locator<PestCropService>();
  final _cropService = locator<CropService>();
  final _diseaseCropService = locator<DiseaseCropService>();
  final _diseaseCropFileService = locator<DiseaseCropFileService>();
  final _cropDiseaseCropService = locator<CropDiseaseCropService>();
  final _userPestFavoriteService = locator<UserPestFavoriteService>();
  final _userDiseaseCropFavoriteService = locator<UserDiseaseCropFavoriteService>();
  final _farmCropService = locator<FarmCropService>();
  final mainProvider = locator<MainProvider>();
  final _measurementUnitsService = locator<MeasurementUnitService>();
  final _genderService = locator<GenderService>();
  final _parasiteLivestockService = locator<ParasiteLivestockService>();
  final _diseaseLivestockService = locator<DiseaseLivestockService>();
  final _livestockCharacteristicTypeService =
      locator<LivestockCharacteristicTypeService>();
  final _stageService = locator<StageService>();
  final _parasiteLivestockClassificationService = locator<ParasiteLivestockClassificationService>();
  final _parasiteLivestockControlTypeService = locator<ParasiteLivestockControlTypeService>();
  final _userParasiteLivestockFavoriteService = locator<UserParasiteLivestockFavoriteService>();
  final _userDiseaseLivestockFavoriteService = locator<UserDiseaseLivestockFavoriteService>();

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

  // Crop
  List<CropDiseaseCropModel> _cropsDiseaseCrops = [];
  List<CropModel> _crops = [];
  List<CropModel> _plantedCrops = [];

  // Parasite
  List<ParasiteLivestockModel> _parasiteLivestock = [];
  List<ParasiteLivestockControlTypeModel> _parasiteLivestockControltypes = [];
  List<ParasiteLivestockClassificationModel> _parasiteLivestockClassifications = [];

  // Favorites
  Set<int> _favoriteLivestockIds = {};
  Set<int> _favoritePestIds = {};
  Set<int> _favoriteDiseaseCropIds = {};
  Set<int> _favoriteParasiteLivestockIds = {};
  Set<int> _favoriteDiseaseLivestockIds = {};

  // Filters & State
  int? _selectedPurposeId;
  String _searchQuery = '';
  OrderEnum _currentOrder = OrderEnum.asc;
  OrderEnum livestockOrder = OrderEnum.asc;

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

  List<LivestockModel> get filteredLivestock => _filteredLivestock;

  List<PestModel> get pests => _filteredPests;

  List<DiseaseCropModel> get diseases => _filteredDiseases;

  List<CropModel> get plantedCrops => _plantedCrops;

  List<StageModel> get stages => _stages;

  int? get selectedPurposeId => _selectedPurposeId;

  String get searchQuery => _searchQuery;

  OrderEnum get currentOrder => _currentOrder;

  List<ParasiteLivestockClassificationModel> get parasiteLivestockClassifications =>
      _parasiteLivestockClassifications;

  List<ParasiteLivestockControlTypeModel> get parasiteLivestockControlTypes =>
      _parasiteLivestockControltypes;

  Set<int> get userParasiteLivestockFavorites => _favoriteParasiteLivestockIds;

  Set<int> get userDiseaseLivestockFavorites => _favoriteDiseaseLivestockIds;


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
        _loadUserLivestockFavorites(),
        _loadCrops(),
        _loadPlantedCrops(),
        _loadPests(),
        _loadPestCrops(),
        _loadUserPestFavorites(),
        _loadPestFiles(),
        _loadDiseaseCrops(),
        _loadCropDiseaseCrops(),
        _loadUserDiseaseCropFavorites(),
        _loadDiseaseCropFiles(),
        _loadParasiteLivestockClassifications(),
        _loadParasiteLivestockControlTypes(),
        _loadUserParasiteFavorites(),
        _loadDiseaseLivestockFavorites(),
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
  Future<void> _loadStages() async =>
      _stages = await _stageService.loadStages();

  Future<void> _loadPurposes() async =>
      _purposes = await _purposeService.loadPurposes();

  Future<void> _loadMeasurementUnits() async =>
      _measurementUnits = await _measurementUnitsService.loadMeasurementUnits();

  Future<void> _loadGenders() async =>
      _genders = await _genderService.loadGenders();

  Future<void> _loadLivestock() async =>
      _allLivestock = await _livestockService.loadLivestock();

  Future<void> _loadLivestockCharacteristicTypes() async =>
      _livestockCharacteristicTypes = await _livestockCharacteristicTypeService
          .loadLivestockCharacteristicTypes();

  Future<void> _loadParasiteLivestock() async => _parasiteLivestock =
      await _parasiteLivestockService.loadParasiteLivestock();

  Future<void> _loadDiseaseLivestock() async =>
      _diseaseLivestock = await _diseaseLivestockService.loadDiseaseLivestock();

  Future<void> _loadUserLivestockFavorites() async {
    final favs = await _favoriteService.loadUserLivestockFavorites();
    _favoriteLivestockIds = favs.map((e) => e.livestockId).toSet();
  }

  Future<void> _loadCrops() async => _crops = await _cropService.loadCrop();

  Future<void> _loadPlantedCrops() async {
    _plantedCrops = await _cropService.loadPlantedCrops();
  }

  Future<void> _loadPests() async => _allPests = await _pestService.loadPests();

  Future<void> _loadPestFiles() async => await _pestFileService.loadPestFiles();

  Future<void> _loadPestCrops() async =>
      _pestCrops = await _pestCropService.loadPestCrops();

  Future<void> _loadUserPestFavorites() async {
    final favs = await _userPestFavoriteService.loadUserPestFavorites();
    _favoritePestIds = favs.map((e) => e.pestId).toSet();
  }

  Future<void> _loadDiseaseCrops() async => _allDiseaseCrops = await _diseaseCropService.loadDiseaseCrops();

  Future<void> _loadDiseaseCropFiles() async => await _diseaseCropFileService.loadDiseaseCropFiles();

  Future<void> _loadCropDiseaseCrops() async =>
      _cropsDiseaseCrops = await _cropDiseaseCropService.loadCropDiseaseCrops();

  Future<void> _loadUserDiseaseCropFavorites() async {
    final favs = await _userDiseaseCropFavoriteService.loadUserDiseaseCropFavorites();
    _favoriteDiseaseCropIds = favs.map((e) => e.diseaseCropId).toSet();
  }

  Future<void> _loadUserParasiteFavorites() async {
    final favs = await _userParasiteLivestockFavoriteService.loadUserParasiteLivestockFavorites();
    _favoriteParasiteLivestockIds = favs.map((e) => e.parasiteLivestockId).toSet();
  }

  Future<void> _loadDiseaseLivestockFavorites() async {
    final favs = await _userDiseaseLivestockFavoriteService.loadUserDiseaseLivestockFavorites();
    _favoriteDiseaseLivestockIds = favs.map((e) => e.diseaseLivestockId).toSet();
  }

  Future<void> _loadParasiteLivestockClassifications() async => _parasiteLivestockClassifications =
      await _parasiteLivestockClassificationService.loadParasiteLivestockClassifications();

  Future<void> _loadParasiteLivestockControlTypes() async => _parasiteLivestockControltypes =
      await _parasiteLivestockControlTypeService.loadParasiteLivestockControlTypes();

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

  void setOrder(OrderEnum order) {
    if (_currentOrder == order) return;
    _currentOrder = order;
    _triggerFilterUpdate();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedPurposeId = null;
    _currentOrder = OrderEnum.asc;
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
  }

  void _applyLivestockFilters() {
    List<LivestockModel> temp = List.from(livestock);
    if (_selectedPurposeId != null) {
      temp = temp
          .where((element) => element.purposeId == _selectedPurposeId)
          .toList();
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
      return _currentOrder == OrderEnum.asc
          ? nameA.compareTo(nameB)
          : nameB.compareTo(nameA);
    });
    _filteredLivestock = temp;
  }

  void _applyPestFilters() {
    List<PestModel> temp = List.from(_allPests);
    if (_selectedLibraryActivityTypeEnum == LibraryActivityTypeEnum.crop) {
      temp = temp
          .where((element) => _favoritePestIds.contains(element.pestId))
          .toList();
    }
    if (_searchQuery.isNotEmpty) {
      final queryLower = _searchQuery.toLowerCase();
      temp = temp.where((element) {
        final name = element.name.toLowerCase();
        final scientificallyName = element.scientificallyName.toLowerCase();
        return name.contains(queryLower) ||
            scientificallyName.contains(queryLower);
      }).toList();
    }
    temp.sort((a, b) {
      final nameA = a.name.toLowerCase();
      final nameB = b.name.toLowerCase();
      return _currentOrder == OrderEnum.asc
          ? nameA.compareTo(nameB)
          : nameB.compareTo(nameA);
    });
    _filteredPests = temp;
  }

  void _applyDiseaseCropFilters() {
    List<DiseaseCropModel> temp = List.from(_allDiseaseCrops);
    if (_selectedLibraryActivityTypeEnum == LibraryActivityTypeEnum.crop) {
      temp = temp.where((element) => _favoriteDiseaseCropIds.contains(element.diseaseCropId)).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final queryLower = _searchQuery.toLowerCase();
      temp = temp.where((element) {
        final name = element.name.toLowerCase();
        final scientificallyName = element.scientificallyName.toLowerCase();
        return name.contains(queryLower) ||
            scientificallyName.contains(queryLower);
      }).toList();
    }
    temp.sort((a, b) {
      final nameA = a.name.toLowerCase();
      final nameB = b.name.toLowerCase();
      return _currentOrder == OrderEnum.asc
          ? nameA.compareTo(nameB)
          : nameB.compareTo(nameA);
    });
    _filteredDiseases = temp;
  }

  Future<bool> _toggleFavorite({
    required int id,
    required Set<int> favoriteSet,
    required Future<bool> Function() apiCall,
    VoidCallback? onUpdateFilters,
  }) async {
    final isFav = favoriteSet.contains(id);

    if (isFav) {
      favoriteSet.remove(id);
    } else {
      favoriteSet.add(id);
    }

    onUpdateFilters?.call();
    notifyListeners();

    try {
      final success = await apiCall();

      if (!success) {
        _revertFavoriteChange(id, favoriteSet, isFav);
        onUpdateFilters?.call();
        notifyListeners();
        return false;
      }

      return true;
    } catch (_) {
      _revertFavoriteChange(id, favoriteSet, isFav);
      onUpdateFilters?.call();
      notifyListeners();
      return false;
    }
  }

  void _revertFavoriteChange(int id, Set<int> set, bool wasFav) {
    if (wasFav) {
      set.add(id);
    } else {
      set.remove(id);
    }
  }

  // Favorite Management
  Future<bool> toggleUserLivestockFavorite(int livestockId) async {
    return _toggleFavorite(
      id: livestockId,
      favoriteSet: _favoriteLivestockIds,
      onUpdateFilters: _applyLivestockFilters,
      apiCall: () => _favoriteService.upsertUserLivestockFavorite(
        UserLivestockFavoriteUpsert(livestockId: livestockId),
      ),
    );
  }

  Future<bool> toggleUserPestFavorite(int pestId) async {
    return _toggleFavorite(
      id: pestId,
      favoriteSet: _favoritePestIds,
      onUpdateFilters: _applyPestFilters,
      apiCall: () => _favoriteService.upsertUserPestFavorite(
        UserPestFavoriteUpsert(pestId: pestId),
      ),
    );
  }

  Future<bool> toggleUserDiseaseCropFavorite(int diseaseCropId) async {
    return _toggleFavorite(
      id: diseaseCropId,
      favoriteSet: _favoriteDiseaseCropIds,
      onUpdateFilters: _applyDiseaseCropFilters,
      apiCall: () => _favoriteService.upsertUserDiseaseCropFavorite(
        UserDiseaseCropFavoriteUpsert(diseaseCropId: diseaseCropId),
      ),
    );
  }

  Future<bool> toggleUserParasiteLivestockFavorite(int parasiteLivestockId) async {
    return _toggleFavorite(
      id: parasiteLivestockId,
      favoriteSet: _favoriteParasiteLivestockIds,
      apiCall: () => _favoriteService.upsertUserParasiteLivestockFavorite(
        UserParasiteLivestockFavoriteUpsert(parasiteLivestockId: parasiteLivestockId),
      ),
    );
  }

  Future<bool> toggleUserDiseaseLivestockFavorite(int diseaseLivestockId) async {
    return _toggleFavorite(
      id: diseaseLivestockId,
      favoriteSet: _favoriteDiseaseLivestockIds,
      apiCall: () => _favoriteService.upsertUserDiseaseLivestockFavorite(
        UserDiseaseLivestockFavoriteUpsert(diseaseLivestockId: diseaseLivestockId),
      ),
    );
  }

  List<LibraryCardModel> buildLivestockCards(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return filteredLivestock.map((item) {
      return LibraryCardModel(
        id: item.livestockId,
        title: item.name,
        imageUrl: item.thumbnail ?? '',
        isFavorite: isLivestockFavorite(item.livestockId),
        upsertFavorite: (value) async {
          try {
            await toggleUserLivestockFavorite(value);
          } catch (error) {
            _showError();
          }
        },
        description:
            '${l10n.libraryLivestockPurposeLabel}: ${getPurposeNameById(item.purposeId)}',
      );
    }).toList();
  }

  List<LibraryCardModel> buildPestCards(BuildContext context, {int? cropId}) {
    final l10n = AppLocalizations.of(context)!;

    List<PestModel> pestsToRender;
    if (cropId != null) {
      pestsToRender = getPestsForCrop(cropId);
    } else {
      pestsToRender = pests; // this is the pre-filtered _filteredPests
    }

    return pestsToRender.map((pest) {
      final affectedCropsNames = getPestCropsByPestId(
        pest.pestId,
      ).map((pc) => getCropByCropId(pc.cropId).name).join(', ');

      return LibraryCardModel(
        id: pest.pestId,
        title: pest.name,
        imageUrl: pest.thumbnail ?? '',
        isFavorite: isPestFavorite(pest.pestId),
        upsertFavorite: (value) async {
          try {
            await toggleUserPestFavorite(value);
          } catch (error) {
            _showError();
          }
        },
        description: '${l10n.libraryAffectedCropsLabel} $affectedCropsNames',
      );
    }).toList();
  }

  List<LibraryCardModel> buildDiseaseCards(
    BuildContext context, {
    int? cropId,
  }) {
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
        isFavorite: isDiseaseFavorite(disease.diseaseCropId),
        upsertFavorite: (value) async {
          try {
            await toggleUserDiseaseCropFavorite(value);
          } catch (error) {
            _showError();
          }
        },
        description: '${l10n.libraryAffectedCropsLabel} $affectedCropsNames',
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

  bool isLivestockFavorite(int livestockId) =>
      _favoriteLivestockIds.contains(livestockId);

  bool isPestFavorite(int pestId) => _favoritePestIds.contains(pestId);

  bool isDiseaseFavorite(int diseaseId) => _favoriteDiseaseCropIds.contains(diseaseId);

  List<PestModel> getPestsForCrop(int cropId) {
    final pestIds = _pestCrops
        .where((pc) => pc.cropId == cropId)
        .map((pc) => pc.pestId)
        .toSet();
    List<PestModel> temp = _allPests
        .where((p) => pestIds.contains(p.pestId))
        .toList();

    if (_searchQuery.isNotEmpty) {
      final queryLower = _searchQuery.toLowerCase();
      temp = temp.where((element) {
        final name = element.name.toLowerCase();
        final scientificallyName = element.scientificallyName.toLowerCase();
        return name.contains(queryLower) ||
            scientificallyName.contains(queryLower);
      }).toList();
    }

    temp.sort((a, b) {
      final nameA = a.name.toLowerCase();
      final nameB = b.name.toLowerCase();
      return _currentOrder == OrderEnum.asc
          ? nameA.compareTo(nameB)
          : nameB.compareTo(nameA);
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
        return name.contains(queryLower) ||
            scientificallyName.contains(queryLower);
      }).toList();
    }

    temp.sort((a, b) {
      final nameA = a.name.toLowerCase();
      final nameB = b.name.toLowerCase();
      return _currentOrder == OrderEnum.asc
          ? nameA.compareTo(nameB)
          : nameB.compareTo(nameA);
    });

    return temp;
  }

  List<PestCropModel> getPestCropsByPestId(int pestId) =>
      _pestCrops.where((c) => c.pestId == pestId).toList();

  List<CropDiseaseCropModel> getCropDiseaseCropByDiseaseCropId(
    int diseaseCropId,
  ) => _cropsDiseaseCrops
      .where((c) => c.diseaseCropId == diseaseCropId)
      .toList();

  CropModel getCropByCropId(int cropId) =>
      _crops.firstWhere((c) => c.cropId == cropId);

  void setSearchBarHintText(String hintText) {
    if (mainProvider.searchBarHintText != hintText) {
      mainProvider.setSearchBarHintText(hintText);
    }
  }

  String buildCropFavoriteSectionLabel(
    CropFavoriteSectionEnum cfs,
    AppLocalizations l10n,
  ) {
    switch (cfs) {
      case CropFavoriteSectionEnum.pests:
        return l10n.libraryCropPestTabLabel;
      case CropFavoriteSectionEnum.diseases:
        return l10n.libraryCropDiseaseTabLabel;
    }
  }

  String buildLibraryTypeLabel(
    LibraryActivityTypeEnum type,
    AppLocalizations l10n,
  ) {
    switch (type) {
      case LibraryActivityTypeEnum.crop:
        return l10n.libraryCropTabLabel;
      case LibraryActivityTypeEnum.livestock:
        return l10n.libraryLivestockTabLabel;
    }
  }

  String buildLivestockSectionLabel(
    LivestockSectionEnum livestockSection,
    AppLocalizations l10n,
  ) {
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
}
