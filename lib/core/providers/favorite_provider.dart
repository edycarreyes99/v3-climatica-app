import 'package:flutter/material.dart';
import 'package:v3_climatica_app/data/api/dtos/user_crop_favorite/user_crop_favorite_upsert.dart';
//import 'package:v3_climatica_app/data/api/dtos/user_crop_favorite/user_crop_favorite_upsert.dart';
import 'package:v3_climatica_app/data/api/dtos/user_disease_crop_favorite/user_disease_crop_favorite_upsert.dart';
import 'package:v3_climatica_app/data/api/dtos/user_disease_livestock_favorite/user_disease_livestock_favorite_upsert.dart';
import 'package:v3_climatica_app/data/api/dtos/user_livestock_favorite/user_livestock_favorite_upsert.dart';
import 'package:v3_climatica_app/data/api/dtos/user_parasite_livestock_favorite/user_parasite_livestock_favorite_upsert.dart';
import 'package:v3_climatica_app/data/api/dtos/user_pasture_favorite/user_pasture_favorite_upsert.dart';
import 'package:v3_climatica_app/data/api/dtos/user_pest_favorite/user_pest_favorite_upsert.dart';

import 'package:v3_climatica_app/domain/services/favorite_service.dart';
import 'package:v3_climatica_app/domain/services/user_crop_favorite_service.dart';
import 'package:v3_climatica_app/domain/services/user_disease_crop_favorite_service.dart';
import 'package:v3_climatica_app/domain/services/user_disease_livestock_favorite_service.dart';
import 'package:v3_climatica_app/domain/services/user_parasite_livestock_favorite_service.dart';
import 'package:v3_climatica_app/domain/services/user_pasture_favorite_service.dart';
import 'package:v3_climatica_app/domain/services/user_pest_favorite_service.dart';
import 'package:v3_climatica_app/locator.dart';

class FavoriteProvider extends ChangeNotifier {
  // Services
  final _favoriteService = locator<FavoriteService>();

  final _userCropFavoriteService = locator<UserCropFavoriteService>();
  final _userPestFavoriteService = locator<UserPestFavoriteService>();
  final _userDiseaseCropFavoriteService =
      locator<UserDiseaseCropFavoriteService>();
  final _userParasiteLivestockFavoriteService =
      locator<UserParasiteLivestockFavoriteService>();
  final _userDiseaseLivestockFavoriteService =
      locator<UserDiseaseLivestockFavoriteService>();
  final _userPastureFavoriteService = locator<UserPastureFavoriteService>();

  // Favorites
  Set<int> _favoriteCropIds = {};
  Set<int> _favoriteLivestockIds = {};
  Set<int> _favoritePestIds = {};
  Set<int> _favoriteDiseaseCropIds = {};
  Set<int> _favoriteParasiteLivestockIds = {};
  Set<int> _favoriteDiseaseLivestockIds = {};
  Set<int> _favoritePastureIds = {};

  // Getters
  Set<int> get favoriteCropIds => _favoriteCropIds;
  Set<int> get favoriteLivestockIds => _favoriteLivestockIds;
  Set<int> get favoritePestIds => _favoritePestIds;
  Set<int> get favoriteDiseaseCropIds => _favoriteDiseaseCropIds;
  Set<int> get favoriteParasiteLivestockIds => _favoriteParasiteLivestockIds;
  Set<int> get favoriteDiseaseLivestockIds => _favoriteDiseaseLivestockIds;
  Set<int> get favoritePastureIds => _favoritePastureIds;

  // Loaders
  Future<void> loadAllFavorites() async {
    await Future.wait([
      _loadUserCropFavorites(),
      _loadUserLivestockFavorites(),
      _loadUserPestFavorites(),
      _loadUserDiseaseCropFavorites(),
      _loadUserParasiteFavorites(),
      _loadDiseaseLivestockFavorites(),
      _loadUserPastureFavorites(),
    ]);
    notifyListeners();
  }

  void clear() {
    _favoriteCropIds.clear();
    _favoriteLivestockIds.clear();
    _favoritePestIds.clear();
    _favoriteDiseaseCropIds.clear();
    _favoriteParasiteLivestockIds.clear();
    _favoriteDiseaseLivestockIds.clear();
    _favoritePastureIds.clear();
    notifyListeners();
  }

  Future<void> _loadUserCropFavorites() async {
    final favs = await _userCropFavoriteService.loadUserCropFavorites();
    _favoriteCropIds = favs.map((e) => e.cropId).toSet();
  }

  Future<void> _loadUserLivestockFavorites() async {
    final favs = await _favoriteService.loadUserLivestockFavorites();
    _favoriteLivestockIds = favs.map((e) => e.livestockId).toSet();
  }

  Future<void> _loadUserPestFavorites() async {
    final favs = await _userPestFavoriteService.loadUserPestFavorites();
    _favoritePestIds = favs.map((e) => e.pestId).toSet();
  }

  Future<void> _loadUserDiseaseCropFavorites() async {
    final favs = await _userDiseaseCropFavoriteService
        .loadUserDiseaseCropFavorites();
    _favoriteDiseaseCropIds = favs.map((e) => e.diseaseCropId).toSet();
  }

  Future<void> _loadUserParasiteFavorites() async {
    final favs = await _userParasiteLivestockFavoriteService
        .loadUserParasiteLivestockFavorites();
    _favoriteParasiteLivestockIds = favs
        .map((e) => e.parasiteLivestockId)
        .toSet();
  }

  Future<void> _loadDiseaseLivestockFavorites() async {
    final favs = await _userDiseaseLivestockFavoriteService
        .loadUserDiseaseLivestockFavorites();
    _favoriteDiseaseLivestockIds = favs
        .map((e) => e.diseaseLivestockId)
        .toSet();
  }

  Future<void> _loadUserPastureFavorites() async {
    final favs = await _userPastureFavoriteService.loadUserPastureFavorites();
    _favoritePastureIds = favs.map((e) => e.pastureId).toSet();
  }

  // Favorite Management
  Future<bool> _toggleFavorite({
    required int id,
    required Set<int> favoriteSet,
    required Future<bool> Function() apiCall,
  }) async {
    final wasFav = favoriteSet.contains(id);

    // optimistic update
    if (wasFav) {
      favoriteSet.remove(id);
    } else {
      favoriteSet.add(id);
    }
    notifyListeners();

    try {
      final success = await apiCall();
      if (!success) {
        _revertFavoriteChange(id, favoriteSet, wasFav);
        notifyListeners();
        return false;
      }
      return true;
    } catch (_) {
      _revertFavoriteChange(id, favoriteSet, wasFav);
      notifyListeners();
      return false;
    }
  }

  void _revertFavoriteChange(int id, Set<int> set, bool wasFav) {
    if (wasFav) {
      set.add(id);
    } else {
      set.remove(id);
    }
  }

  // --- CROP ---
  Future<bool> toggleUserCropFavorite(int cropId) async {
    return _toggleFavorite(
      id: cropId,
      favoriteSet: _favoriteCropIds,
      apiCall: () => _favoriteService.upsertUserCropFavorite(
        UserCropFavoriteUpsert(cropId: cropId),
      ),
    );
  }

  // --- LIVESTOCK ---
  Future<bool> toggleUserLivestockFavorite(int livestockId) async {
    return _toggleFavorite(
      id: livestockId,
      favoriteSet: _favoriteLivestockIds,
      apiCall: () => _favoriteService.upsertUserLivestockFavorite(
        UserLivestockFavoriteUpsert(livestockId: livestockId),
      ),
    );
  }

  // --- PESTS ---
  Future<bool> toggleUserPestFavorite(int pestId) async {
    return _toggleFavorite(
      id: pestId,
      favoriteSet: _favoritePestIds,
      apiCall: () => _favoriteService.upsertUserPestFavorite(
        UserPestFavoriteUpsert(pestId: pestId),
      ),
    );
  }

  // --- DISEASES CROP ---
  Future<bool> toggleUserDiseaseCropFavorite(int diseaseCropId) async {
    return _toggleFavorite(
      id: diseaseCropId,
      favoriteSet: _favoriteDiseaseCropIds,
      apiCall: () => _favoriteService.upsertUserDiseaseCropFavorite(
        UserDiseaseCropFavoriteUpsert(diseaseCropId: diseaseCropId),
      ),
    );
  }

  // --- PARASITES LIVESTOCK ---
  Future<bool> toggleUserParasiteLivestockFavorite(
    int parasiteLivestockId,
  ) async {
    return _toggleFavorite(
      id: parasiteLivestockId,
      favoriteSet: _favoriteParasiteLivestockIds,
      apiCall: () => _favoriteService.upsertUserParasiteLivestockFavorite(
        UserParasiteLivestockFavoriteUpsert(
          parasiteLivestockId: parasiteLivestockId,
        ),
      ),
    );
  }

  // --- DISEASES LIVESTOCK ---
  Future<bool> toggleUserDiseaseLivestockFavorite(
    int diseaseLivestockId,
  ) async {
    return _toggleFavorite(
      id: diseaseLivestockId,
      favoriteSet: _favoriteDiseaseLivestockIds,
      apiCall: () => _favoriteService.upsertUserDiseaseLivestockFavorite(
        UserDiseaseLivestockFavoriteUpsert(
          diseaseLivestockId: diseaseLivestockId,
        ),
      ),
    );
  }

  // --- PASTURE ---
  Future<bool> toggleUserPastureFavorite(int pastureId) async {
    return _toggleFavorite(
      id: pastureId,
      favoriteSet: _favoritePastureIds,
      apiCall: () => _favoriteService.upsertUserPastureFavorite(
        UserPastureFavoriteUpsert(pastureId: pastureId),
      ),
    );
  }

  // Helpers
  bool isCropFavorite(int cropId) => _favoriteCropIds.contains(cropId);
  bool isLivestockFavorite(int livestockId) =>
      _favoriteLivestockIds.contains(livestockId);
  bool isPestFavorite(int pestId) => _favoritePestIds.contains(pestId);
  bool isDiseaseFavorite(int diseaseId) =>
      _favoriteDiseaseCropIds.contains(diseaseId);
  bool isParasiteLivestockFavorite(int parasiteId) =>
      _favoriteParasiteLivestockIds.contains(parasiteId);
  bool isDiseaseLivestockFavorite(int diseaseId) =>
      _favoriteDiseaseLivestockIds.contains(diseaseId);
  bool isPastureFavorite(int pastureId) =>
      _favoritePastureIds.contains(pastureId);
}
