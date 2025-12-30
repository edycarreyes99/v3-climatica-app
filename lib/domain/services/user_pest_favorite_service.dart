import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/data/api/controllers/favorite_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/user_pest_favorite/user_pest_favorite_upsert.dart';
import 'package:v3_climatica_app/data/db/entities/user_pest_favorite_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/user_pest_favorite_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/user_pest_favorite_model.dart';

class UserPestFavoriteService {
  final FavoriteController favoriteController;
  final UserPestFavoriteRepository userPestFavoriteRepository;
  final AuthPreferences authPreferences;

  UserPestFavoriteService({
    required this.userPestFavoriteRepository,
    required this.authPreferences,
    required this.favoriteController,
  });

  Future<List<UserPestFavoriteModel>> loadUserPestFavorites() async {
    try {
      final entities = await userPestFavoriteRepository.getAll();
      return entities.map((e) {
        return UserPestFavoriteModel(userId: e.userId, pestId: e.pestId);
      }).toList();
    } catch (error) {
      rethrow;
    }
  }

  Future<bool> upsertUserPestFavorite(UserPestFavoriteUpsert userPestFavoriteInsert) async {
    try {
      final userId = authPreferences.getUserId();
      if (userId == null) return false;

      final userPestFavoriteEntity = UserPestFavoriteEntity(
        userId: userId,
        pestId: userPestFavoriteInsert.pestId,
      );

      final existingUserPestFavorite = await userPestFavoriteRepository
          .getByUserIdAndPestId(userId, userPestFavoriteInsert.pestId);

      if (existingUserPestFavorite != null) {
        await userPestFavoriteRepository.deleteByUserIdAndPestId(
          userId,
          userPestFavoriteInsert.pestId,
        );
      } else {
        final localSaveResult = await userPestFavoriteRepository.insert(
          userPestFavoriteEntity,
        );
        if (!localSaveResult) return false;
      }

      if (await NetworkUtil.hasConnection()) {
        final remoteSaveResponse = await favoriteController.upsertUserPestFavorite(
          userPestFavoriteInsert,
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
