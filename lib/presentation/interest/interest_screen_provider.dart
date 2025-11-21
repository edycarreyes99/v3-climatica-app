import 'package:flutter/material.dart';
import 'package:v3_climatica_app/domain/models/crop_model.dart';
import 'package:v3_climatica_app/domain/models/livestock_model.dart';
import 'package:v3_climatica_app/domain/models/pasture_model.dart';
import 'package:v3_climatica_app/domain/providers/crop_provider.dart';
import 'package:v3_climatica_app/domain/providers/livestock_provider.dart';
import 'package:v3_climatica_app/domain/providers/pasture_provider.dart';
import 'package:v3_climatica_app/domain/providers/user_crop_provider.dart';
import 'package:v3_climatica_app/domain/providers/user_livestock_provider.dart';
import 'package:v3_climatica_app/domain/providers/user_pasture_provider.dart';
import 'package:v3_climatica_app/locator.dart';

enum InterestStatus { idle, loading, loaded, error }

class InterestScreenProvider extends ChangeNotifier {
  final cropProvider = locator<CropProvider>();
  final livestockProvider = locator<LivestockProvider>();
  final pastureProvider = locator<PastureProvider>();

  final userCropProvider = locator<UserCropProvider>();
  final userLivestockProvider = locator<UserLivestockProvider>();
  final userPastureProvider = locator<UserPastureProvider>();

  InterestStatus _status = InterestStatus.idle;
  InterestStatus get status => _status;

  bool get isLoading => _status == InterestStatus.loading;

  List<CropModel> crops = [];
  List<LivestockModel> livestock = [];
  List<PastureModel> pastures = [];

  List<CropModel> selectedCrops = [];
  List<LivestockModel> selectedBreeds = [];
  List<PastureModel> selectedPastures = [];

  Future<void> loadData() async {
    _status = InterestStatus.loading;
    notifyListeners();

    try {
      // Load each provider from local DB
      await cropProvider.loadCrops();
      await livestockProvider.loadLivestock();
      await pastureProvider.loadPasture();
      await userCropProvider.loadUserCrops();
      await userLivestockProvider.loadUserLivestocks();
      await userPastureProvider.loadUserPastures();

      crops = cropProvider.crops;
      livestock = livestockProvider.livestock;
      pastures = pastureProvider.pastures;
 
     final selectedCropIds = userCropProvider.userCrop
          .map((e) => e.cropId)
          .toList();
      selectedCrops = crops
          .where((c) => selectedCropIds.contains(c.cropId))
          .toList();

      final selectedLivestockIds = userLivestockProvider.userLivestock
          .map((e) => e.livestockId)
          .toList();
      selectedBreeds = livestock
          .where((l) => selectedLivestockIds.contains(l.livestockId))
          .toList();

      final selectedPastureIds = userPastureProvider.userPasture
          .map((e) => e.pastureId)
          .toList();
      selectedPastures = pastures
          .where((p) => selectedPastureIds.contains(p.pastureId))
          .toList();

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
