import 'package:v3_climatica_app/data/db/dao/user_crop_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_crop_entity.dart';

class UserCropRepository {
  final UserCropDao _dao;

  UserCropRepository(this._dao);

  Future<List<UserCropEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncUserCrop(List<UserCropEntity> list) async {
    return _dao.syncUserCrop(list);
  }

  Future<void> updateUserCrop(List<UserCropEntity> list) async {
    return _dao.updateUserCrop(list);
  }
}
