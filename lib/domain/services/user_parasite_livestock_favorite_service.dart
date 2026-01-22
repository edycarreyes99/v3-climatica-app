import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/data/api/controllers/favorite_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/user_parasite_livestock_favorite/user_parasite_livestock_favorite_upsert.dart';
import 'package:v3_climatica_app/data/db/entities/user_parasite_livestock_favorite_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/user_parasite_livestock_favorite_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/user_parasite_livestock_favorite_model.dart';

class UserParasiteLivestockFavoriteService {
  final FavoriteController favoriteController;
  final UserParasiteLivestockFavoriteRepository userParasiteLivestockFavoriteRepository;
  final AuthPreferences authPreferences;

  UserParasiteLivestockFavoriteService({
    required this.userParasiteLivestockFavoriteRepository,
    required this.authPreferences,
    required this.favoriteController,
  });

  Future<List<UserParasiteLivestockFavoriteModel>> loadUserParasiteLivestockFavorites() async {
    try {
      final entities = await userParasiteLivestockFavoriteRepository.getAll();
      return entities.map((uplf) {
        return UserParasiteLivestockFavoriteModel(
          userId: uplf.userId,
          parasiteLivestockId: uplf.parasiteLivestockId,
        );
      }).toList();
    } catch (error) {
      rethrow;
    }
  }

  Future<bool> upsertUserParasiteLivestockFavorite(
    UserParasiteLivestockFavoriteUpsert userParasiteLivestockFavoriteInsert,
  ) async {
    try {
      final userId = authPreferences.getUserId();
      if (userId == null) return false;

      final userParasiteLivestockFavoriteEntity = UserParasiteLivestockFavoriteEntity(
        userId: userId,
        parasiteLivestockId: userParasiteLivestockFavoriteInsert.parasiteLivestockId,
      );

      final existingUserParasiteLivestockFavorite = await userParasiteLivestockFavoriteRepository
          .getByUserIdAndParasiteLivestockId(
            userId,
            userParasiteLivestockFavoriteInsert.parasiteLivestockId,
          );

      if (existingUserParasiteLivestockFavorite != null) {
        await userParasiteLivestockFavoriteRepository.deleteByUserIdAndParasiteLivestockId(
          userId,
          userParasiteLivestockFavoriteInsert.parasiteLivestockId,
        );
      } else {
        final localSaveResult = await userParasiteLivestockFavoriteRepository.insert(
          userParasiteLivestockFavoriteEntity,
        );
        if (!localSaveResult) return false;
      }

      if (await NetworkUtil.hasConnection()) {
        final remoteSaveResponse = await favoriteController.upsertUserParasiteLivestockFavorite(
          userParasiteLivestockFavoriteInsert,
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
