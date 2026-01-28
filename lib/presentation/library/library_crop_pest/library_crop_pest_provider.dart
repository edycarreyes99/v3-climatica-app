import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/models/pest_file_model.dart';
import 'package:v3_climatica_app/domain/models/pest_model.dart';
import 'package:v3_climatica_app/domain/services/pest_file_service.dart';
import 'package:v3_climatica_app/domain/services/pest_service.dart';
import 'package:v3_climatica_app/locator.dart';

enum LibraryPestCropStateEnum { idle, loadingInitialData, loading, loaded, processing, error }

class LibraryCropPestProvider extends ChangeNotifier {
  final _pestService = locator<PestService>();
  final _pestFileService = locator<PestFileService>();

  int pestId = 0;

  PestModel? selectedPest;

  String pestName = '';

  LibraryPestCropStateEnum _status = LibraryPestCropStateEnum.idle;

  List<PestFileModel> _pestFiles = [];

  List<PestFileModel> get pestFiles => _pestFiles;

  LibraryPestCropStateEnum get status => _status;

  Future<void> fetchInitialData() async {
    _status = LibraryPestCropStateEnum.loadingInitialData;
    notifyListeners();

    try {
      final results = await Future.wait([
        _pestService.getById(pestId), // 0
        _pestFileService.getAllByPestId(pestId), // 1
      ]);

      selectedPest = results[0] as PestModel;
      pestName = selectedPest?.name ?? '';
      _pestFiles = results[1] as List<PestFileModel>;

      _status = LibraryPestCropStateEnum.loaded;
    } catch (error) {
      _status = LibraryPestCropStateEnum.error;
    } finally {
      notifyListeners();
    }
  }
}
