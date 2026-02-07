import 'package:flutter/cupertino.dart';
import 'package:v3_climatica_app/domain/models/pasture_classification_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_cycle_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_file_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_pasture_use_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_use_model.dart';
import 'package:v3_climatica_app/domain/services/pasture_service.dart';
import 'package:v3_climatica_app/locator.dart';
import 'package:v3_climatica_app/presentation/library/models/library_image_model.dart';

enum LibraryPastureStateEnum { idle, loadingInitialData, loading, loaded, processing, error }

class LibraryPastureProvider extends ChangeNotifier {
  final _pastureService = locator<PastureService>();

  int pastureId = 0;
  PastureModel? selectedPasture;
  String pastureName = '';

  List<PastureFileModel> _pastureFiles = [];
  PastureClassificationModel? _pastureClassification;
  List<PastureUseModel> _pastureUses = [];
  List<PasturePastureUseModel> _pasturePastureUses = [];
  PastureCycleModel? _pastureCycle;

  LibraryPastureStateEnum _status = LibraryPastureStateEnum.idle;

  LibraryPastureStateEnum get status => _status;

  List<PastureUseModel> get pastureUses => _pastureUses;

  PastureClassificationModel get pastureClassification => _pastureClassification!;

  List<PasturePastureUseModel> get pasturePastureUses => _pasturePastureUses;

  List<PastureFileModel> get pastureFiles => _pastureFiles;

  PastureCycleModel get pastureCycle => _pastureCycle!;

  Future<void> fetchInitialData() async {
    _status = LibraryPastureStateEnum.loadingInitialData;
    notifyListeners();

    try {
      final libraryPastureModel = await _pastureService.loadLibraryPasture(pastureId);

      _pastureCycle = libraryPastureModel.pastureCycle;
      _pastureFiles = libraryPastureModel.pastureFiles;
      selectedPasture = libraryPastureModel.pasture;
      pastureName = selectedPasture?.name ?? '';
      _pastureClassification = libraryPastureModel.pastureClassification;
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
        images.add(LibraryImageModel(imageUrl: pF.imageUrl));
      });
      return images;
    } catch (error) {
      return List.empty();
    }
  }

  String get
}
