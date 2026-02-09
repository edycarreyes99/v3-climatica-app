import 'package:v3_climatica_app/data/api/dtos/user_crop_favorite/user_crop_favorite_upsert.dart';
import 'package:v3_climatica_app/data/api/dtos/user_disease_crop_favorite/user_disease_crop_favorite_upsert.dart';
import 'package:v3_climatica_app/data/api/dtos/user_disease_livestock_favorite/user_disease_livestock_favorite_upsert.dart';
import 'package:v3_climatica_app/data/api/dtos/user_livestock_favorite/user_livestock_favorite_upsert.dart';
import 'package:v3_climatica_app/data/api/dtos/user_parasite_livestock_favorite/user_parasite_livestock_favorite_upsert.dart';
import 'package:v3_climatica_app/data/api/dtos/user_pasture_favorite/user_pasture_favorite_upsert.dart';
import 'package:v3_climatica_app/data/api/dtos/user_pest_favorite/user_pest_favorite_upsert.dart';
import 'package:v3_climatica_app/domain/models/user_crop_favorite_model.dart';

import 'package:v3_climatica_app/domain/models/user_disease_crop_favorite_model.dart';
import 'package:v3_climatica_app/domain/models/user_disease_livestock_favorite_model.dart';
import 'package:v3_climatica_app/domain/models/user_livestock_favorite_model.dart';
import 'package:v3_climatica_app/domain/models/user_parasite_livestock_favorite_model.dart';
import 'package:v3_climatica_app/domain/models/user_pasture_favorite_model.dart';
import 'package:v3_climatica_app/domain/models/user_pest_favorite_model.dart';
import 'package:v3_climatica_app/domain/services/user_crop_favorite_service.dart';

import 'package:v3_climatica_app/domain/services/user_disease_crop_favorite_service.dart';
import 'package:v3_climatica_app/domain/services/user_disease_livestock_favorite_service.dart';
import 'package:v3_climatica_app/domain/services/user_livestock_favorite_service.dart';
import 'package:v3_climatica_app/domain/services/user_parasite_livestock_favorite_service.dart';
import 'package:v3_climatica_app/domain/services/user_pasture_favorite_service.dart';
import 'package:v3_climatica_app/domain/services/user_pest_favorite_service.dart';

class FavoriteService {
  final UserLivestockFavoriteService userLivestockFavoriteService;
  final UserPestFavoriteService userPestFavoriteService;
  final UserDiseaseCropFavoriteService userDiseaseCropFavoriteService;
  final UserParasiteLivestockFavoriteService
  userParasiteLivestockFavoriteService;
  final UserDiseaseLivestockFavoriteService userDiseaseLivestockFavoriteService;
  final UserPastureFavoriteService userPastureFavoriteService;
  final UserCropFavoriteService userCropFavoriteService;

  FavoriteService({
    required this.userLivestockFavoriteService,
    required this.userPestFavoriteService,
    required this.userDiseaseCropFavoriteService,
    required this.userParasiteLivestockFavoriteService,
    required this.userDiseaseLivestockFavoriteService,
    required this.userPastureFavoriteService,
    required this.userCropFavoriteService,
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
    return await userPestFavoriteService.upsertUserPestFavorite(
      userPestFavoriteInsert,
    );
  }

  Future<List<UserPestFavoriteModel>> loadUserPestFavorites() async {
    return await userPestFavoriteService.loadUserPestFavorites();
  }

  // --- DISEASES CROP ---
  Future<bool> upsertUserDiseaseCropFavorite(
    UserDiseaseCropFavoriteUpsert userDiseaseCropFavoriteInsert,
  ) async {
    return await userDiseaseCropFavoriteService.upsertUserDiseaseCropFavorite(
      userDiseaseCropFavoriteInsert,
    );
  }

  Future<List<UserDiseaseCropFavoriteModel>>
  loadUserDiseaseCropFavorites() async {
    return await userDiseaseCropFavoriteService.loadUserDiseaseCropFavorites();
  }

  // --- PARASITES LIVESTOCK ---
  Future<bool> upsertUserParasiteLivestockFavorite(
    UserParasiteLivestockFavoriteUpsert userParasiteLivestockFavoriteInsert,
  ) async {
    return await userParasiteLivestockFavoriteService
        .upsertUserParasiteLivestockFavorite(
          userParasiteLivestockFavoriteInsert,
        );
  }

  Future<List<UserParasiteLivestockFavoriteModel>>
  loadUserParasiteLivestockFavorites() async {
    return await userParasiteLivestockFavoriteService
        .loadUserParasiteLivestockFavorites();
  }

  // --- DISEASES LIVESTOCK ---
  Future<bool> upsertUserDiseaseLivestockFavorite(
    UserDiseaseLivestockFavoriteUpsert userDiseaseLivestockFavoriteInsert,
  ) async {
    return await userDiseaseLivestockFavoriteService
        .upsertUserDiseaseLivestockFavorite(userDiseaseLivestockFavoriteInsert);
  }

  Future<List<UserDiseaseLivestockFavoriteModel>>
  loadUserDiseaseLivestockFavorites() async {
    return await userDiseaseLivestockFavoriteService
        .loadUserDiseaseLivestockFavorites();
  }

  // --- PASTURES ---
  Future<bool> upsertUserPastureFavorite(
    UserPastureFavoriteUpsert userPastureFavoriteUpsert,
  ) async {
    return await userPastureFavoriteService.upsertUserPastureFavorite(
      userPastureFavoriteUpsert,
    );
  }

  Future<List<UserPastureFavoriteModel>> loadUserPastureFavorites() async {
    return await userPastureFavoriteService.loadUserPastureFavorites();
  }

  // --- CROP ---
  Future<bool> upsertUserCropFavorite(
    UserCropFavoriteUpsert userCropFavoriteInsert,
  ) async {
    return await userCropFavoriteService.upsertUserCropFavorite(
      userCropFavoriteInsert,
    );
  }

  Future<List<UserCropFavoriteModel>> loadUserCropFavorites() async {
    return await userCropFavoriteService.loadUserCropFavorites();
  }
}
