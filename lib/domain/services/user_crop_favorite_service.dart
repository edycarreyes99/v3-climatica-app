import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/data/api/controllers/favorite_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/user_crop_favorite/user_crop_favorite_upsert.dart';
import 'package:v3_climatica_app/data/db/entities/user_crop_favorite_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/user_crop_favorite_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/user_crop_favorite_model.dart';

class UserCropFavoriteService {
  final FavoriteController favoriteController;
  final UserCropFavoriteRepository userCropFavoriteRepository;
  final AuthPreferences authPreferences;

  UserCropFavoriteService({
    required this.userCropFavoriteRepository,
    required this.authPreferences,
    required this.favoriteController,
  });

  Future<List<UserCropFavoriteModel>> loadUserCropFavorites() async {
    try {
      final entities = await userCropFavoriteRepository.getAll();
      return entities.map((ucf) {
        return UserCropFavoriteModel(userId: ucf.userId, cropId: ucf.cropId);
      }).toList();
    } catch (error) {
      rethrow;
    }
  }

  Future<bool> upsertUserCropFavorite(
    UserCropFavoriteUpsert userCropFavoriteInsert,
  ) async {
    try {
      final userId = authPreferences.getUserId();
      if (userId == null) return false;

      final userCropFavoriteEntity = UserCropFavoriteEntity(
        userId: userId,
        cropId: userCropFavoriteInsert.cropId,
      );

      final existingUserCropFavorite = await userCropFavoriteRepository
          .getByUserIdAndCropId(userId, userCropFavoriteInsert.cropId);

      if (existingUserCropFavorite != null) {
        await userCropFavoriteRepository.deleteByUserIdAndCropId(
          userId,
          userCropFavoriteInsert.cropId,
        );
      } else {
        final localSaveResult = await userCropFavoriteRepository.insert(
          userCropFavoriteEntity,
        );
        if (!localSaveResult) return false;
      }

      if (await NetworkUtil.hasConnection()) {
        final remoteSaveResponse = await favoriteController.upsertUserCropFavorite(
          userCropFavoriteInsert,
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
