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
import 'package:v3_climatica_app/domain/providers/user_provider.dart';
import 'package:v3_climatica_app/locator.dart';

enum InterestStatus { idle, loading, loaded, error }

class InterestScreenProvider extends ChangeNotifier {
  final cropProvider = locator<CropProvider>();
  final livestockProvider = locator<LivestockProvider>();
  final pastureProvider = locator<PastureProvider>();

  final userCropProvider = locator<UserCropProvider>();
  final userLivestockProvider = locator<UserLivestockProvider>();
  final userPastureProvider = locator<UserPastureProvider>();
  final userProvider = locator<UserProvider>();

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

  Future<bool> updateSelectedPastures(List<PastureModel> selected) async {
    try {
      // Convertir modelos a IDs
      final ids = selected.map((e) => e.pastureId).toList();

      // Llamar al provider real de dominio
      final result = await userPastureProvider.updateUserPastures(ids);

      // Actualizar estado interno de la pantalla
      selectedPastures = selected;
      notifyListeners();

      return result;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateSelectedCrops(List<CropModel> selected) async {
    try {
      // Convertir modelos a IDs
      final ids = selected.map((e) => e.cropId).toList();

      // Llamar al provider de dominio real
      final result = await userCropProvider.updateUserCrops(ids);

      // Actualizar estado interno de pantalla
      selectedCrops = selected;
      notifyListeners();

      return result;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateSelectedLivestock(List<LivestockModel> selected) async {
    try {
      // Convertir modelos a IDs
      final ids = selected.map((e) => e.livestockId).toList();

      // Llamar al provider de dominio real
      final result = await userLivestockProvider.updateUserLivestocks(ids);

      // Actualizar estado interno de pantalla
      selectedBreeds = selected;
      notifyListeners();

      return result;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateUserInterest() async {
    try {
      _status = InterestStatus.loading;
      notifyListeners();

      final result = await userProvider.updateUserInterest();

      _status = result ? InterestStatus.loaded : InterestStatus.error;
      notifyListeners();

      return result;
    } catch (_) {
      _status = InterestStatus.error;
      notifyListeners();
      return false;
    }
  }
}
