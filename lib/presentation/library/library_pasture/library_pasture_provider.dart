import 'package:flutter/cupertino.dart';
import 'package:v3_climatica_app/core/enums/library_pasture_section_enum.dart';
import 'package:v3_climatica_app/domain/models/library_pasture_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_classification_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_cycle_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_file_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_manage_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_manage_type_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_nutrition_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_use_model.dart';
import 'package:v3_climatica_app/domain/services/pasture_manage_type_service.dart';
import 'package:v3_climatica_app/domain/services/pasture_service.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/models/library_image_model.dart';

enum LibraryPastureStateEnum {
  idle,
  loadingInitialData,
  loading,
  loaded,
  processing,
  error,
}

class LibraryPastureProvider extends ChangeNotifier {
  final _pastureService = locator<PastureService>();
  final _pastureManageTypeService = locator<PastureManageTypeService>();

  int pastureId = 0;
  PastureModel? selectedPasture;
  String pastureName = '';
  int _selectedPastureSection = LibraryPastureSectionEnum.description.value;

  List<PastureFileModel> _pastureFiles = [];
  PastureClassificationModel? _pastureClassification;
  List<PastureUseModel> _pastureUses = [];
  PastureCycleModel? _pastureCycle;
  List<PastureNutritionModel> _pastureNutrition = [];
  List<PastureManageModel> _pastureManages = [];
  List<PastureManageTypeModel> _pastureManageTypes = [];

  LibraryPastureStateEnum _status = LibraryPastureStateEnum.idle;

  LibraryPastureStateEnum get status => _status;

  List<PastureUseModel> get pastureUses => _pastureUses;

  List<PastureNutritionModel> get pastureNutrition => _pastureNutrition;

  PastureClassificationModel? get pastureClassification =>
      _pastureClassification;

  List<PastureFileModel> get pastureFiles => _pastureFiles;

  PastureCycleModel? get pastureCycle => _pastureCycle;

  List<PastureManageTypeModel> get pastureManageTypes => _pastureManageTypes;

  List<PastureManageModel> get pastureManages => _pastureManages;

  int get selectedPastureSection => _selectedPastureSection;

  set selectedPastureSection(int value) {
    _selectedPastureSection = value;
    notifyListeners();
  }

  Future<void> fetchInitialData() async {
    _status = LibraryPastureStateEnum.loadingInitialData;
    notifyListeners();

    try {
      final results = await Future.wait([
        _pastureService.loadLibraryPasture(pastureId),
        _pastureManageTypeService.loadPastureManageTypes(),
      ]);

      final libraryPastureModel = results[0] as LibraryPastureModel;

      _pastureClassification = libraryPastureModel.pastureClassification;
      _pastureUses = libraryPastureModel.pastureUses;
      _pastureCycle = libraryPastureModel.pastureCycle;
      _pastureFiles = libraryPastureModel.pastureFiles;
      _pastureNutrition = libraryPastureModel.pastureNutrition;
      _pastureManages = libraryPastureModel.pastureManages;

      selectedPasture = libraryPastureModel.pasture;
      pastureName = selectedPasture?.name ?? '';

      _pastureManageTypes = results[1] as List<PastureManageTypeModel>;

      _status = LibraryPastureStateEnum.loaded;
    } catch (error) {
      _status = LibraryPastureStateEnum.error;
    } finally {
      notifyListeners();
    }
  }

  List<LibraryImageModel> buildPastureImages() {
    try {
      final images = <LibraryImageModel>[];
      pastureFiles.where((lf) => lf.pastureId == pastureId).forEach((pF) {
        images.add(LibraryImageModel(id: pastureId, imageUrl: pF.imageUrl));
      });
      return images;
    } catch (error) {
      return List.empty();
    }
  }

  String getPastureUses() {
    return pastureUses.map((pU) => pU.name).join(', ');
  }
}
