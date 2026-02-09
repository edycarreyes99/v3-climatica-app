import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/stage_enum.dart';
import 'package:v3_climatica_app/domain/models/crop_file_model.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/crop_practice_model.dart';
import 'package:v3_climatica_app/domain/models/crop_variety_model.dart';
import 'package:v3_climatica_app/domain/models/library_crop_model.dart';
import 'package:v3_climatica_app/domain/services/crop_service.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/models/library_image_model.dart';

enum LibraryCropStateEnum { idle, loading, loaded, processing, error }

class LibraryCropProvider extends ChangeNotifier {
  final _cropService = locator<CropService>();

  int cropId = 0;
  CropModel? selectedCrop;
  String cropName = '';

  LibraryCropStateEnum _status = LibraryCropStateEnum.idle;

  // Data Lists (Specific to the crop)
  List<CropFileModel> _cropFiles = [];
  List<CropVarietyModel> _cropVarieties = [];
  List<CropPracticeModel> _cropPractices = [];

  int _selectedGoodPracticeStage = StageEnum.preSowing.value;

  int get selectedGoodPracticeStage => _selectedGoodPracticeStage;

  set selectedGoodPracticeStage(int value) {
    _selectedGoodPracticeStage = value;
    notifyListeners();
  }

  LibraryCropStateEnum get status => _status;

  List<CropPracticeModel> get cropPractices => _cropPractices;

  Future<void> fetchInitialData() async {
    _status = LibraryCropStateEnum.loading;
    notifyListeners();

    try {
      final LibraryCropModel result = await _cropService.loadLibraryCrop(
        cropId,
      );

      selectedCrop = result.crop;
      _cropFiles = result.cropFiles;
      _cropVarieties = result.cropVarieties;
      _cropPractices = result.cropPractices;

      _status = LibraryCropStateEnum.loaded;
    } catch (error) {
      _status = LibraryCropStateEnum.error;
    } finally {
      notifyListeners();
    }
  }

  List<LibraryImageModel> buildCropImages() {
    return _cropFiles
        .map((f) => LibraryImageModel(id: cropId, imageUrl: f.imageUrl))
        .toList();
  }

  String getCropVarietiesNames(int? cropId) {
    if (cropId == null) return '';
    return _cropVarieties
        .where((cV) => cV.cropId == cropId)
        .map((cv) => cv.name)
        .join(', ');
  }

  List<CropPracticeModel> getPracticesByStage(int stageId) {
    return _cropPractices.where((p) => p.stageId == stageId).toList()
      ..sort((a, b) => a.position.compareTo(b.position));
  }
}
