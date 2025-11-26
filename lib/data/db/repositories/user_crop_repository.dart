import 'package:v3_climatica_app/data/api/controllers/user_crop_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/user_crop/user_crop_sync_response.dart';
import 'package:v3_climatica_app/data/db/dao/user_crop_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_crop_entity.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';

class UserCropRepository {
  final UserCropDao _dao;
  final AuthPreferences _authPreferences;
  final UserCropController _controller;

  UserCropRepository(this._dao, this._authPreferences, this._controller);

  Future<List<UserCropEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncUserCrops() async {
    final UserCropSyncResponse response = await _controller.syncUserCrop();

    final List<UserCropEntity> list = response.data.map((dto) {
      return UserCropEntity(
        userId: dto.userId,
        cropId: dto.cropId,
        status: dto.status,
      );
    }).toList();

    return _dao.syncUserCrop(list);
  }

  Future<void> updateUserCrop(List<int> cropIds) {
    final userId = _authPreferences.getUserId();

    final userCropsEntityList = cropIds
        .map((id) => UserCropEntity(
          userId: userId!, 
          cropId: id,
          status: true))
        .toList();

    return _dao.updateUserCrop(userCropsEntityList);
  }
}
