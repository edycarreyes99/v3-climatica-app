import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/data/api/controllers/favorite_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/user_pasture_favorite/user_pasture_favorite_upsert.dart';
import 'package:v3_climatica_app/data/db/entities/user_pasture_favorite_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/user_pasture_favorite_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/user_pasture_favorite_model.dart';

class UserPastureFavoriteService {
  final FavoriteController favoriteController;
  final UserPastureFavoriteRepository userPastureFavoriteRepository;
  final AuthPreferences authPreferences;

  UserPastureFavoriteService({
    required this.userPastureFavoriteRepository,
    required this.authPreferences,
    required this.favoriteController,
  });

  Future<List<UserPastureFavoriteModel>> loadUserPastureFavorites() async {
    try {
      final entities = await userPastureFavoriteRepository.getAll();
      return entities.map((upf) {
        return UserPastureFavoriteModel(
          userId: upf.userId,
          pastureId: upf.pastureId,
        );
      }).toList();
    } catch (_) {
      rethrow;
    }
  }

  Future<bool> upsertUserPastureFavorite(
    UserPastureFavoriteUpsert userPastureFavoriteUpsert,
  ) async {
    try {
      final userId = authPreferences.getUserId();
      if (userId == null) return false;

      final entity = UserPastureFavoriteEntity(
        userId: userId,
        pastureId: userPastureFavoriteUpsert.pastureId,
      );

      final existing = await userPastureFavoriteRepository
          .getByUserIdAndPastureId(userId, userPastureFavoriteUpsert.pastureId);

      if (existing != null) {
        await userPastureFavoriteRepository.deleteByUserIdAndPastureId(
          userId,
          userPastureFavoriteUpsert.pastureId,
        );
      } else {
        final localSaveResult = await userPastureFavoriteRepository.insert(
          entity,
        );
        if (!localSaveResult) return false;
      }

      if (await NetworkUtil.hasConnection()) {
        final remoteSaveResponse = await favoriteController
            .upsertUserPastureFavorite(userPastureFavoriteUpsert);
        if (!remoteSaveResponse.success) return false;
        if (remoteSaveResponse.data == null) return false;
        if (remoteSaveResponse.errorCode != null) return false;
      } else {
        return false;
      }

      return true;
    } catch (_) {
      return false;
    }
  }
}
