import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/library_disease_crop_section_enum.dart';
import 'package:v3_climatica_app/domain/models/crop_disease_crop_model.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/disease_crop_file_model.dart';
import 'package:v3_climatica_app/domain/models/disease_crop_model.dart';
import 'package:v3_climatica_app/domain/services/crop_disease_crop_service.dart';
import 'package:v3_climatica_app/domain/services/crop_service.dart';
import 'package:v3_climatica_app/domain/services/disease_crop_file_service.dart';
import 'package:v3_climatica_app/domain/services/disease_crop_service.dart';
import 'package:v3_climatica_app/l10n/app_localizations.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/models/library_image_model.dart';
import 'package:v3_climatica_app/presentation/shared/models/item_horizontal_model.dart';

enum LibraryDiseaseCropStateEnum { idle, loadingInitialData, loading, loaded, processing, error }

class LibraryDiseaseCropProvider extends ChangeNotifier {
  final _diseaseCropService = locator<DiseaseCropService>();
  final _diseaseCropFileService = locator<DiseaseCropFileService>();
  final _cropDiseaseCropService = locator<CropDiseaseCropService>();
  final _cropService = locator<CropService>();

  int diseaseCropId = 0;

  DiseaseCropModel? selectedDiseaseCrop;

  String diseaseCropName = '';

  LibraryDiseaseCropStateEnum _status = LibraryDiseaseCropStateEnum.idle;

  List<DiseaseCropFileModel> _diseaseCropFiles = [];

  List<CropDiseaseCropModel> _cropDiseaseCrops = [];

  List<CropModel> _hostCrops = [];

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
        _diseaseCropService.getById(diseaseCropId), // 0
        _diseaseCropFileService.loadDiseaseCropFilesById(diseaseCropId), // 1
        _cropDiseaseCropService.loadCropDiseaseCropsByDiseaseCropId(diseaseCropId), // 2
      ]);
      // 0
      selectedDiseaseCrop = results[0] as DiseaseCropModel;

      diseaseCropName = selectedDiseaseCrop?.name ?? '';

      // 1
      _diseaseCropFiles = results[1] as List<DiseaseCropFileModel>;

      // 2
      _cropDiseaseCrops = results[2] as List<CropDiseaseCropModel>;

      final cropIds = _cropDiseaseCrops.map((e) => e.cropId).toList();

      _hostCrops = await _cropService.getAllByIds(cropIds);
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

  List<ItemHorizontalModel> buildDiseaseCropHostCrops() {
    return _hostCrops
        .map((hC) => ItemHorizontalModel(name: hC.name, imageUrl: hC.iconUrl, id: hC.cropId))
        .toList();
  }
}
