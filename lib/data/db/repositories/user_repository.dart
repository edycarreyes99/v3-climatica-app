import 'package:v3_climatica_app/data/db/dao/user_crop_favorite_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_livestock_favorite_dao.dart';
import 'package:v3_climatica_app/data/db/dao/user_pasture_favorite_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_crop_favorite_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_livestock_favorite_entity.dart';
import 'package:v3_climatica_app/data/db/entities/user_pasture_favorite_entity.dart';

class UserRepository {
  final UserDao _dao;
  final UserCropFavoriteDao _userCropFavoriteDao;
  final UserLivestockFavoriteDao _userLivestockFavoriteDao;
  final UserPastureFavoriteDao _userPastureFavoriteDao;

  UserRepository(
    this._dao,
    this._userCropFavoriteDao,
    this._userLivestockFavoriteDao,
    this._userPastureFavoriteDao,
  );

  Future<UserEntity?> getById(int userId) {
    return _dao.getById(userId);
  }

  Future<void> insert(UserEntity user) {
    return _dao.insert(user);
  }

  Future<int?> getUserOnboardingState(int userId) {
    return _dao.getUserOboardingState(userId);
  }

  Future<void> updateUserInformation(
    int userId,
    int userTypeId,
    int userOnboardingState,
    int resilienceLevelId,
    int resilienceScore,
  ) {
    return _dao.updateUserInformation(
      userTypeId,
      userOnboardingState,
      resilienceLevelId,
      resilienceScore,
      userId,
    );
  }

  Future<void> updateUserResilience(
    int userId,
    int resilienceLevelId,
    int resilienceScore,
  ) {
    return _dao.updateUserResilience(
      resilienceLevelId,
      resilienceScore,
      userId,
    );
  }

  Future<void> updatePhoneNumber(int userId, String phoneNumber) {
    return _dao.updatePhoneNumber(userId, phoneNumber);
  }

  Future<void> updateProfile(UserEntity user) {
    return _dao.updateProfile(user);
  }

  Future<void> updateUserFavorite(
    int userId,
    List<int> crops,
    List<int> livestock,
    List<int> pastures,
  ) async {
    final cropIds = crops.toSet().toList();
    final livestockIds = livestock.toSet().toList();
    final pastureIds = pastures.toSet().toList();

    // create entities
    final userCropFavorites = cropIds
        .map((cropId) => UserCropFavoriteEntity(userId: userId, cropId: cropId))
        .toList();

    final userLivestockFavorites = livestockIds
        .map(
          (livestockId) => UserLivestockFavoriteEntity(
            userId: userId,
            livestockId: livestockId,
          ),
        )
        .toList();

    final userPastureFavorites = pastureIds
        .map(
          (pastureId) =>
              UserPastureFavoriteEntity(userId: userId, pastureId: pastureId),
        )
        .toList();

    // 1) clean
    await _userCropFavoriteDao.clear();
    await _userLivestockFavoriteDao.clear();
    await _userPastureFavoriteDao.clear();

    // 2) inser
    if (userCropFavorites.isNotEmpty) {
      await _userCropFavoriteDao.insertAll(userCropFavorites);
    }
    if (userLivestockFavorites.isNotEmpty) {
      await _userLivestockFavoriteDao.insertAll(userLivestockFavorites);
    }
    if (userPastureFavorites.isNotEmpty) {
      await _userPastureFavoriteDao.insertAll(userPastureFavorites);
    }
  }
}
