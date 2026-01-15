import 'package:v3_climatica_app/data/api/dtos/user_disease_crop_favorite/user_disease_crop_favorite_upsert.dart';
import 'package:v3_climatica_app/data/api/dtos/user_livestock_favorite/user_livestock_favorite_upsert.dart';
import 'package:v3_climatica_app/data/api/dtos/user_pest_favorite/user_pest_favorite_upsert.dart';
import 'package:v3_climatica_app/domain/models/user_disease_crop_favorite_model.dart';
import 'package:v3_climatica_app/domain/models/user_livestock_favorite_model.dart';
import 'package:v3_climatica_app/domain/models/user_pest_favorite_model.dart';
import 'package:v3_climatica_app/domain/services/user_disease_crop_favorite_service.dart';
import 'package:v3_climatica_app/domain/services/user_livestock_favorite_service.dart';
import 'package:v3_climatica_app/domain/services/user_pest_favorite_service.dart';

class FavoriteService {
  final UserLivestockFavoriteService userLivestockFavoriteService;
  final UserPestFavoriteService userPestFavoriteService;
  final UserDiseaseCropFavoriteService userDiseaseCropFavoriteService;

  FavoriteService({
    required this.userLivestockFavoriteService,
    required this.userPestFavoriteService,
    required this.userDiseaseCropFavoriteService,
  });

  // --- LIVESTOCK ---
  Future<bool> upsertUserLivestockFavorite(
    UserLivestockFavoriteUpsert userLivestockFavoriteInsert,
  ) async {
    return await userLivestockFavoriteService.upsertUserLivestockFavorite(
      userLivestockFavoriteInsert,
    );
  }

  Future<List<UserLivestockFavoriteModel>> loadUserLivestockFavorites() async {
    return await userLivestockFavoriteService.loadUserLivestockFavorites();
  }

  // --- PESTS ---
  Future<bool> upsertUserPestFavorite(
    UserPestFavoriteUpsert userPestFavoriteInsert,
  ) async {
    return await userPestFavoriteService.upsertUserPestFavorite(userPestFavoriteInsert);
  }

  Future<List<UserPestFavoriteModel>> loadUserPestFavorites() async {
    return await userPestFavoriteService.loadUserPestFavorites();
  }

  // --- DISEASES ---
  Future<bool> upsertUserDiseaseCropFavorite(
    UserDiseaseCropFavoriteUpsert userDiseaseCropFavoriteInsert,
  ) async {
    return await userDiseaseCropFavoriteService.upsertUserDiseaseCropFavorite(
      userDiseaseCropFavoriteInsert,
    );
  }

  Future<List<UserDiseaseCropFavoriteModel>> loadUserDiseaseCropFavorites() async {
    return await userDiseaseCropFavoriteService.loadUserDiseaseCropFavorites();
  }
}
