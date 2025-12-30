import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/data/api/controllers/favorite_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/user_livestock_favorite/user_livestock_favorite_upsert.dart';
import 'package:v3_climatica_app/data/db/entities/user_livestock_favorite_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/user_livestock_favorite_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/user_livestock_favorite_model.dart';

class UserLivestockFavoriteService {
  final FavoriteController favoriteController;
  final UserLivestockFavoriteRepository userLivestockFavoriteRepository;
  final AuthPreferences authPreferences;

  UserLivestockFavoriteService({
    required this.userLivestockFavoriteRepository,
    required this.authPreferences,
    required this.favoriteController,
  });

  Future<List<UserLivestockFavoriteModel>> loadUserLivestockFavorites() async {
    try {
      final entities = await userLivestockFavoriteRepository.getAll();
      return entities.map((ulf) {
        return UserLivestockFavoriteModel(userId: ulf.userId, livestockId: ulf.livestockId);
      }).toList();
    } catch (error) {
      rethrow;
    }
  }

  Future<bool> upsertUserLivestockFavorite(
    UserLivestockFavoriteUpsert userLivestockFavoriteInsert,
  ) async {
    try {
      final userId = authPreferences.getUserId();
      if (userId == null) return false;

      final userLivestockFavoriteEntity = UserLivestockFavoriteEntity(
        userId: userId,
        livestockId: userLivestockFavoriteInsert.livestockId,
      );

      final existingUserLivestockFavorite = await userLivestockFavoriteRepository
          .getByUserIdAndLivestockId(userId, userLivestockFavoriteInsert.livestockId);

      if (existingUserLivestockFavorite != null) {
        await userLivestockFavoriteRepository.deleteByUserIdAndLivestockId(
          userId,
          userLivestockFavoriteInsert.livestockId,
        );
      } else {
        final localSaveResult = await userLivestockFavoriteRepository.insert(
          userLivestockFavoriteEntity,
        );
        if (!localSaveResult) return false;
      }

      if (await NetworkUtil.hasConnection()) {
        final remoteSaveResponse = await favoriteController.upsertUserLivestockFavorite(
          userLivestockFavoriteInsert,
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
