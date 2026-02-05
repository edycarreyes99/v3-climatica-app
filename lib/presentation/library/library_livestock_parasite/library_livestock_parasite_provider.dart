import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/library_livestock_parasite_section_enum.dart';
import 'package:v3_climatica_app/core/providers/favorite_provider.dart';
import 'package:v3_climatica_app/domain/models/library_parasite_livestock_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_file_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_classification_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_control_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_control_type_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_damage_model.dart';
import 'package:v3_climatica_app/domain/models/parasite_livestock_model.dart';
import 'package:v3_climatica_app/domain/services/parasite_livestock_classification_service.dart';
import 'package:v3_climatica_app/domain/services/parasite_livestock_control_type_service.dart';
import 'package:v3_climatica_app/domain/services/parasite_livestock_service.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/models/library_image_model.dart';

enum LibraryParasiteLivestockStateEnum {
  idle,
  loadingInitialData,
  loading,
  loaded,
  processing,
  error,
}

class LibraryLivestockParasiteProvider extends ChangeNotifier {
  final _parasiteLivestockService = locator<ParasiteLivestockService>();
  final _parasiteLivestockClassificationService = locator<ParasiteLivestockClassificationService>();
  final _parasiteLivestockControlTypeService = locator<ParasiteLivestockControlTypeService>();
  final _favoriteProvider = locator<FavoriteProvider>();

  int parasiteLivestockId = 0;

  ParasiteLivestockModel? selectedParasiteLivestock;

  String parasiteLivestockName = '';

  LibraryParasiteLivestockStateEnum _status = LibraryParasiteLivestockStateEnum.idle;

  int _selectedSection = LibraryLivestockParasiteSectionEnum.damageType.value;

  List<ParasiteFileModel> _parasiteFiles = [];
  List<ParasiteLivestockDamageModel> _parasiteLivestockDamages = [];
  List<ParasiteLivestockControlTypeModel> _parasiteLivestockControlTypes = [];
  List<ParasiteLivestockControlModel> _parasiteLivestockControls = [];
  List<ParasiteLivestockClassificationModel> _parasiteLivestockClassifications = [];

  LibraryParasiteLivestockStateEnum get status => _status;

  List<ParasiteFileModel> get parasiteFiles => _parasiteFiles;

  List<ParasiteLivestockDamageModel> get parasiteLivestockDamages => _parasiteLivestockDamages;

  List<ParasiteLivestockControlTypeModel> get parasiteLivestockControlTypes =>
      _parasiteLivestockControlTypes;

  List<ParasiteLivestockControlModel> get parasiteLivestockControls => _parasiteLivestockControls;

  List<ParasiteLivestockClassificationModel> get parasiteLivestockClassifications =>
      _parasiteLivestockClassifications;

  int get selectedSection => _selectedSection;

  set selectedSection(int value) {
    _selectedSection = value;
    notifyListeners();
  }

  LibraryLivestockParasiteProvider() {
    _favoriteProvider.addListener(_onFavoritesChanged);
  }

  @override
  void dispose() {
    _favoriteProvider.removeListener(_onFavoritesChanged);
    super.dispose();
  }

  void _onFavoritesChanged() {
    notifyListeners();
  }

  Future<void> fetchInitialData() async {
    _status = LibraryParasiteLivestockStateEnum.loadingInitialData;
    notifyListeners();

    try {
      final results = await Future.wait([
        _loadParasiteLivestockClassifications(),
        _loadParasiteLivestockControlTypes(),
        _parasiteLivestockService.loadLibraryParasite(parasiteLivestockId),
      ]);

      final parasiteLivestockModel = results[2] as LibraryParasiteLivestockModel;

      selectedParasiteLivestock = parasiteLivestockModel.parasiteLivestock!;
      parasiteLivestockName = selectedParasiteLivestock!.name;
      _parasiteFiles = parasiteLivestockModel.parasiteFiles;
      _parasiteLivestockDamages = parasiteLivestockModel.parasiteLivestockDamages;
      _parasiteLivestockControls = parasiteLivestockModel.parasiteLivestockControls;
      _parasiteLivestockControlTypes = results[1] as List<ParasiteLivestockControlTypeModel>;
      _parasiteLivestockClassifications = results[0] as List<ParasiteLivestockClassificationModel>;

      _status = LibraryParasiteLivestockStateEnum.loaded;
    } catch (error) {
      _status = LibraryParasiteLivestockStateEnum.error;
    } finally {
      notifyListeners();
    }
  }

  List<LibraryImageModel> buildParasiteLivestockImages() {
    return _parasiteFiles
        .map((f) => LibraryImageModel(imageUrl: f.imageUrl, id: f.parasiteId))
        .toList();
  }

  String getParasiteLivestockClassificationName() {
    if (selectedParasiteLivestock == null) return '';

    if (_parasiteLivestockClassifications.isEmpty) return '';

    final classification = _parasiteLivestockClassifications.firstWhere(
      (element) =>
          element.parasiteLivestockClassificationId ==
          selectedParasiteLivestock!.parasiteLivestockClassificationId,
      orElse: () => ParasiteLivestockClassificationModel(
        parasiteLivestockClassificationId: -1,
        name: '',
        status: false,
      ),
    );

    return classification.name;
  }

  bool getIsParasiteLivestockFavorite() {
    return _favoriteProvider.isParasiteLivestockFavorite(parasiteLivestockId);
  }

  Future<void> _loadParasiteLivestockClassifications() async => _parasiteLivestockClassifications =
      await _parasiteLivestockClassificationService.loadParasiteLivestockClassifications();

  Future<void> _loadParasiteLivestockControlTypes() async => _parasiteLivestockControlTypes =
      await _parasiteLivestockControlTypeService.loadParasiteLivestockControlTypes();
}
