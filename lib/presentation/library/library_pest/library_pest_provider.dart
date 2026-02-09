import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/enums/item_horizontal_type_enum.dart';
import 'package:v3_climatica_app/core/enums/library_pest_section_enum.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/library_pest_model.dart';
import 'package:v3_climatica_app/domain/models/pest_crop_model.dart';
import 'package:v3_climatica_app/domain/models/pest_file_model.dart';
import 'package:v3_climatica_app/domain/models/pest_model.dart';
import 'package:v3_climatica_app/domain/services/crop_service.dart';
import 'package:v3_climatica_app/domain/services/pest_service.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/models/library_image_model.dart';
import 'package:v3_climatica_app/presentation/shared/models/item_horizontal_model.dart';

enum LibraryPestStateEnum { idle, loadingInitialData, loading, loaded, processing, error }

class LibraryPestProvider extends ChangeNotifier {
  final _pestService = locator<PestService>();
  final _cropService = locator<CropService>();

  int pestId = 0;

  PestModel? selectedPest;

  String pestName = '';

  LibraryPestStateEnum _status = LibraryPestStateEnum.idle;

  List<PestFileModel> _pestFiles = [];

  List<CropModel> _hostCrops = [];

  List<PestCropModel> _pestCrops = [];

  int _selectedPestSection = LibraryPestSectionEnum.description.value;

  List<PestFileModel> get pestFiles => _pestFiles;

  LibraryPestStateEnum get status => _status;

  int get selectedPestSection => _selectedPestSection;

  set selectedPestSection(int value) {
    _selectedPestSection = value;
    notifyListeners();
  }

  Future<void> fetchInitialData() async {
    _status = LibraryPestStateEnum.loadingInitialData;
    notifyListeners();

    try {
      final LibraryPestModel libraryPestModel = await _pestService.loadLibraryPest(pestId);

      selectedPest = libraryPestModel.pestModel;

      pestName = selectedPest?.name ?? '';

      _pestFiles = libraryPestModel.pestFiles;

      _pestCrops = libraryPestModel.pestCrops;

      final cropIds = _pestCrops.map((e) => e.cropId).toList();

      _hostCrops = await _cropService.getAllByIds(cropIds);

      _status = LibraryPestStateEnum.loaded;
    } catch (error) {
      _status = LibraryPestStateEnum.error;
    } finally {
      notifyListeners();
    }
  }

  List<LibraryImageModel> buildPestImages() {
    return _pestFiles.map((e) => LibraryImageModel(id: pestId, imageUrl: e.imageUrl)).toList();
  }

  List<ItemHorizontalModel> buildPestHostCrops() {
    return _hostCrops
        .map(
          (hC) => ItemHorizontalModel(
            name: hC.name,
            imageUrl: hC.iconUrl,
            id: hC.cropId,
            typeId: ItemHorizontalTypeEnum.crop.value,
          ),
        )
        .toList();
  }
}
