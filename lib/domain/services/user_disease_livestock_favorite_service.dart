import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/data/api/controllers/favorite_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/user_disease_livestock_favorite/user_disease_livestock_favorite_upsert.dart';
import 'package:v3_climatica_app/data/db/entities/user_disease_livestock_favorite_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/user_disease_livestock_favorite_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/user_disease_livestock_favorite_model.dart';

class UserDiseaseLivestockFavoriteService {
  final FavoriteController favoriteController;
  final UserDiseaseLivestockFavoriteRepository userDiseaseLivestockFavoriteRepository;
  final AuthPreferences authPreferences;

  UserDiseaseLivestockFavoriteService({
    required this.userDiseaseLivestockFavoriteRepository,
    required this.authPreferences,
    required this.favoriteController,
  });

  Future<List<UserDiseaseLivestockFavoriteModel>> loadUserDiseaseLivestockFavorites() async {
    try {
      final entities = await userDiseaseLivestockFavoriteRepository.getAll();
      return entities.map((udlf) {
        return UserDiseaseLivestockFavoriteModel(
          userId: udlf.userId,
          diseaseLivestockId: udlf.diseaseLivestockId,
        );
      }).toList();
    } catch (error) {
      rethrow;
    }
  }

  Future<bool> upsertUserDiseaseLivestockFavorite(
    UserDiseaseLivestockFavoriteUpsert userDiseaseLivestockFavoriteInsert,
  ) async {
    try {
      final userId = authPreferences.getUserId();
      if (userId == null) return false;

      final userDiseaseLivestockFavoriteEntity = UserDiseaseLivestockFavoriteEntity(
        userId: userId,
        diseaseLivestockId: userDiseaseLivestockFavoriteInsert.diseaseLivestockId,
      );

      final existingUserDiseaseLivestockFavorite = await userDiseaseLivestockFavoriteRepository
          .getByUserIdAndDiseaseLivestockId(
            userId,
            userDiseaseLivestockFavoriteInsert.diseaseLivestockId,
          );

      if (existingUserDiseaseLivestockFavorite != null) {
        await userDiseaseLivestockFavoriteRepository.deleteByUserIdAndDiseaseLivestockId(
          userId,
          userDiseaseLivestockFavoriteInsert.diseaseLivestockId,
        );
      } else {
        final localSaveResult = await userDiseaseLivestockFavoriteRepository.insert(
          userDiseaseLivestockFavoriteEntity,
        );
        if (!localSaveResult) return false;
      }

      if (await NetworkUtil.hasConnection()) {
        final remoteSaveResponse = await favoriteController.upsertUserDiseaseLivestockFavorite(
          userDiseaseLivestockFavoriteInsert,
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
