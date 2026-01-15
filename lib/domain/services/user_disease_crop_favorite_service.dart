import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/data/api/controllers/favorite_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/user_disease_crop_favorite/user_disease_crop_favorite_upsert.dart';
import 'package:v3_climatica_app/data/db/entities/user_disease_crop_favorite_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/user_disease_crop_favorite_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/user_disease_crop_favorite_model.dart';

class UserDiseaseCropFavoriteService {
  final FavoriteController favoriteController;
  final UserDiseaseCropFavoriteRepository userDiseaseCropFavoriteRepository;
  final AuthPreferences authPreferences;

  UserDiseaseCropFavoriteService({
    required this.userDiseaseCropFavoriteRepository,
    required this.authPreferences,
    required this.favoriteController,
  });

  Future<List<UserDiseaseCropFavoriteModel>> loadUserDiseaseCropFavorites() async {
    try {
      final entities = await userDiseaseCropFavoriteRepository.getAll();
      return entities.map((e) {
        return UserDiseaseCropFavoriteModel(userId: e.userId, diseaseCropId: e.diseaseCropId);
      }).toList();
    } catch (error) {
      rethrow;
    }
  }

  Future<bool> upsertUserDiseaseCropFavorite(
    UserDiseaseCropFavoriteUpsert userDiseaseCropFavoriteInsert,
  ) async {
    try {
      final userId = authPreferences.getUserId();
      if (userId == null) return false;

      final userDiseaseCropFavoriteEntity = UserDiseaseCropFavoriteEntity(
        userId: userId,
        diseaseCropId: userDiseaseCropFavoriteInsert.diseaseCropId,
      );

      final existingUserDiseaseCropFavorite =
          await userDiseaseCropFavoriteRepository.getByUserIdAndDiseaseCropId(
        userId,
        userDiseaseCropFavoriteInsert.diseaseCropId,
      );

      if (existingUserDiseaseCropFavorite != null) {
        await userDiseaseCropFavoriteRepository.deleteByUserIdAndDiseaseId(
          userId,
          userDiseaseCropFavoriteInsert.diseaseCropId,
        );
      } else {
        final localSaveResult = await userDiseaseCropFavoriteRepository.insert(
          userDiseaseCropFavoriteEntity,
        );
        if (!localSaveResult) return false;
      }

      if (await NetworkUtil.hasConnection()) {
        final remoteSaveResponse =
            await favoriteController.upsertUserDiseaseCropFavorite(
          userDiseaseCropFavoriteInsert,
        );
        if (!remoteSaveResponse.success) return false;
        if (remoteSaveResponse.data == null) return false;
        if (remoteSaveResponse.errorCode != null) return false;
      } else {
        return false;
      }
      return true;
    } catch (e) {
      return false;
    }
  }
}
