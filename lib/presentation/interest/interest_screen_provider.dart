import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';
import 'package:v3_climatica_app/domain/providers/crop_provider.dart';
import 'package:v3_climatica_app/domain/providers/livestock_provider.dart';
import 'package:v3_climatica_app/domain/providers/pasture_provider.dart';
import 'package:v3_climatica_app/locator.dart';

enum InterestStatus { idle, loading, loaded, error }

class InterestScreenProvider extends ChangeNotifier {
  final cropProvider = locator<CropProvider>();
  final livestockProvider = locator<LivestockProvider>();
  final pastureProvider = locator<PastureProvider>();

  InterestStatus _status = InterestStatus.idle;
  InterestStatus get status => _status;

  bool get isLoading => _status == InterestStatus.loading;

  List<CropModel> crops = [];
  List<LivestockModel> livestock = [];
  List<PastureModel> pastures = [];

  Future<void> loadData() async {
    _status = InterestStatus.loading;
    notifyListeners();

    try {
      // Load each provider from local DB
      await cropProvider.loadCrops();
      await livestockProvider.loadLivestock();
      await pastureProvider.loadPasture();

      crops = cropProvider.crops;
      livestock = livestockProvider.livestock;
      pastures = pastureProvider.pastures;

      _status = InterestStatus.loaded;
    } catch (e) {
      _status = InterestStatus.error;
    }

    notifyListeners();
  }

  void reset() {
    _status = InterestStatus.idle;
    notifyListeners();
  }
}
