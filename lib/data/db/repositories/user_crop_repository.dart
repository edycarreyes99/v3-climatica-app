import 'package:v3_climatica_app/data/db/dao/user_crop_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_crop_entity.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';

class UserCropRepository {
  final UserCropDao _dao;
  final AuthPreferences _authPreferences;

  UserCropRepository(this._dao, this._authPreferences);

  Future<List<UserCropEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncUserCrop(List<UserCropEntity> list) {
    return _dao.syncUserCrop(list);
  }

  Future<void> updateUserCrop(List<int> cropIds) {

    final userId = _authPreferences.getUserId();

    // Create UserCropEntity list from cropIds
    final userCropsEntityList = cropIds
        .map((id) => UserCropEntity(
              userId: userId!,
              cropId: id,
              status: true,
            ))
        .toList();

    return _dao.updateUserCrop(userCropsEntityList);
  }

}
