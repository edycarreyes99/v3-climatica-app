import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/library_disease_crop_section_enum.dart';
import 'package:v3_climatica_app/domain/models/disease_crop_file_model.dart';
import 'package:v3_climatica_app/domain/models/disease_crop_model.dart';
import 'package:v3_climatica_app/domain/services/disease_crop_file_service.dart';
import 'package:v3_climatica_app/domain/services/disease_crop_service.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/models/library_image_model.dart';

enum LibraryDiseaseCropStateEnum { idle, loadingInitialData, loading, loaded, processing, error }

class LibraryDiseaseCropProvider extends ChangeNotifier {
  final _diseaseCropService = locator<DiseaseCropService>();
  final _diseaseCropFileService = locator<DiseaseCropFileService>();

  int diseaseCropId = 0;

  DiseaseCropModel? selectedDiseaseCrop;

  String diseaseCropName = '';

  LibraryDiseaseCropStateEnum _status = LibraryDiseaseCropStateEnum.idle;

  List<DiseaseCropFileModel> _diseaseCropFiles = [];

  int _selectedDiseaseCropSection = LibraryDiseaseCropSectionEnum.description.value;

  int get selectedDiseaseCropSection => _selectedDiseaseCropSection;

  set selectedDiseaseCropSection(int value) {
    _selectedDiseaseCropSection = value;
    notifyListeners();
  }

  List<DiseaseCropFileModel> get diseaseCropFiles => _diseaseCropFiles;

  LibraryDiseaseCropStateEnum get status => _status;

  Future<void> fetchInitialData() async {
    _status = LibraryDiseaseCropStateEnum.loadingInitialData;
    notifyListeners();

    try {
      final results = await Future.wait([
        _diseaseCropService.getById(diseaseCropId),
        _diseaseCropFileService.loadDiseaseCropFilesById(diseaseCropId),
      ]);
      selectedDiseaseCrop = results[0] as DiseaseCropModel;
      diseaseCropName = selectedDiseaseCrop?.name ?? '';
      _diseaseCropFiles = results[1] as List<DiseaseCropFileModel>;
      _status = LibraryDiseaseCropStateEnum.loaded;
    } catch (error) {
      _status = LibraryDiseaseCropStateEnum.error;
    } finally {
      notifyListeners();
    }
  }

  List<LibraryImageModel> buildDiseaseCropImages() {
    return _diseaseCropFiles.map((f) => LibraryImageModel(imageUrl: f.imageUrl)).toList();
  }

  String getDiseaseCropSectionLabel(
    LibraryDiseaseCropSectionEnum diseaseCropSection,
    AppLocalizations l10n,
  ) {
    switch (diseaseCropSection) {
      case LibraryDiseaseCropSectionEnum.description:
        return l10n.libraryDiseaseCropDescriptionSectionTabLabel;
      case LibraryDiseaseCropSectionEnum.symptoms:
        return l10n.libraryDiseaseCropSymptomsSectionTabLabel;
      case LibraryDiseaseCropSectionEnum.controlMeasurements:
        return l10n.libraryDiseaseCropControlMeasurementSectionTabLabel;
    }
  }
}
