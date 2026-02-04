import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/library_livestock_disease_section_enum.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_classification_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_file_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_prevention_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_symptom_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_transmission_model.dart';
import 'package:v3_climatica_app/domain/models/disease_livestock_treatment_model.dart';
import 'package:v3_climatica_app/domain/services/disease_livestock_service.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/favorite_provider.dart';
import 'package:v3_climatica_app/presentation/library/library_provider.dart';
import 'package:v3_climatica_app/presentation/library/models/library_image_model.dart';

enum LibraryLivestockDiseaseStateEnum {
  idle,
  loadingInitialData,
  loading,
  loaded,
  processing,
  error,
}

class LibraryLivestockDiseaseProvider extends ChangeNotifier {
  final LibraryProvider _libraryProvider = locator<LibraryProvider>();
  final _favoriteProvider = locator<FavoriteProvider>();
  final _diseaseLivestockService = locator<DiseaseLivestockService>();

  int diseaseLivestockId = 0;
  DiseaseLivestockModel? selectedDiseaseLivestock;
  String diseaseLivestockName = '';

  LibraryLivestockDiseaseStateEnum _status = LibraryLivestockDiseaseStateEnum.idle;
  int _selectedSection = LibraryLivestockDiseaseSectionEnum.symptoms.value;

  List<DiseaseLivestockFileModel> _diseaseFiles = [];
  List<DiseaseLivestockSymptomModel> _diseaseSymptoms = [];
  List<DiseaseLivestockTransmissionModel> _diseaseTransmissions = [];
  List<DiseaseLivestockPreventionModel> _diseasePreventions = [];
  List<DiseaseLivestockTreatmentModel> _diseaseTreatments = [];
  List<DiseaseLivestockClassificationModel> _diseaseClassifications = [];

  LibraryLivestockDiseaseStateEnum get status => _status;

  List<DiseaseLivestockFileModel> get diseaseFiles => _diseaseFiles;

  List<DiseaseLivestockSymptomModel> get diseaseSymptoms => _diseaseSymptoms;

  List<DiseaseLivestockTransmissionModel> get diseaseTransmissions => _diseaseTransmissions;

  List<DiseaseLivestockPreventionModel> get diseasePreventions => _diseasePreventions;

  List<DiseaseLivestockTreatmentModel> get diseaseTreatments => _diseaseTreatments;

  List<DiseaseLivestockClassificationModel> get diseaseClassifications => _diseaseClassifications;

  int get selectedSection => _selectedSection;

  set selectedSection(int value) {
    _selectedSection = value;
    notifyListeners();
  }

  LibraryLivestockDiseaseProvider() {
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
    _status = LibraryLivestockDiseaseStateEnum.loadingInitialData;
    notifyListeners();

    try {
      final diseaseModel = await _diseaseLivestockService.loadLibraryDiseases();

      selectedDiseaseLivestock = _libraryProvider.diseaseLivestock.firstWhere(
        (d) => d.diseaseLivestockId == diseaseLivestockId,
      );
      diseaseLivestockName = selectedDiseaseLivestock!.name;

      _diseaseFiles = diseaseModel.diseaseLivestockFiles
          .where((f) => f.diseaseLivestockId == diseaseLivestockId)
          .toList();
      _diseaseSymptoms = diseaseModel.diseaseLivestockSymptoms
          .where((s) => s.diseaseLivestockId == diseaseLivestockId)
          .toList();
      _diseaseTransmissions = diseaseModel.diseaseLivestockTransmissions
          .where((t) => t.diseaseLivestockId == diseaseLivestockId)
          .toList();
      _diseasePreventions = diseaseModel.diseaseLivestockPreventions
          .where((p) => p.diseaseLivestockId == diseaseLivestockId)
          .toList();
      _diseaseTreatments = diseaseModel.diseaseLivestockTreatments
          .where((tr) => tr.diseaseLivestockId == diseaseLivestockId)
          .toList();
      _diseaseClassifications = diseaseModel.diseaseLivestockClassifications;

      _status = LibraryLivestockDiseaseStateEnum.loaded;
    } catch (error) {
      _status = LibraryLivestockDiseaseStateEnum.error;
    } finally {
      notifyListeners();
    }
  }

  List<LibraryImageModel> buildDiseaseLivestockImages() {
    return _diseaseFiles
        .map((f) => LibraryImageModel(imageUrl: f.imageUrl, id: f.diseaseLivestockId))
        .toList();
  }

  String getDiseaseLivestockClassificationName() {
    if (selectedDiseaseLivestock == null) return '';
    return _diseaseClassifications
        .firstWhere(
          (element) =>
              element.diseaseLivestockClassificationId ==
              selectedDiseaseLivestock!.diseaseLivestockClassificationId,
          orElse: () => DiseaseLivestockClassificationModel(
            diseaseLivestockClassificationId: 0,
            name: '',
            status: false,
          ),
        )
        .name;
  }

  bool getIsDiseaseLivestockFavorite() {
    return _favoriteProvider.isDiseaseLivestockFavorite(diseaseLivestockId);
  }
}
