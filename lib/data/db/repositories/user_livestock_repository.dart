import 'package:v3_climatica_app/data/api/controllers/user_livestock_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/user_livestock/user_livestock_sync_response.dart';
import 'package:v3_climatica_app/data/db/dao/user_livestock_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_livestock_entity.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';

class UserLivestockRepository {
  final UserLivestockDao _dao;
  final AuthPreferences _authPreferences;
  final UserLivestockController _controller;

  UserLivestockRepository(this._dao, this._authPreferences, this._controller);

  Future<List<UserLivestockEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncUserLivestock() async {
    final UserLivestockSyncResponse response = await _controller.syncUserLivestock();

    final List<UserLivestockEntity> list = response.data.map((dto) {
      return UserLivestockEntity(
        userId: dto.userId,
        livestockId: dto.livestockId,
        status: dto.status,
      );
    }).toList();

    return _dao.syncUserLivestock(list);
  }

  Future<void> updateUserLivestock(List<int> livestockIds) {
    final userId = _authPreferences.getUserId();

    final userlivestockEntityList = livestockIds
        .map((id) => UserLivestockEntity(
              userId: userId!,
              livestockId: id,
              status: true,
            ))
        .toList();

    return _dao.updateUserLivestock(userlivestockEntityList);
  }
}
