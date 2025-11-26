import 'package:v3_climatica_app/data/api/controllers/user_pasture_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/user_pasture/user_pasture_sync_response.dart';
import 'package:v3_climatica_app/data/db/dao/user_pasture_dao.dart';
import 'package:v3_climatica_app/data/db/entities/user_pasture_entity.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';

class UserPastureRepository {
  final UserPastureDao _dao;
  final AuthPreferences _authPreferences;
  final UserPastureController _controller;

  UserPastureRepository(
    this._dao,
    this._authPreferences,
    this._controller,
  );

  Future<List<UserPastureEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncUserPastures() async {
    final UserPastureSyncResponse response = await _controller.syncUserPasture();

    final List<UserPastureEntity> list = response.data.map((dto) {
      return UserPastureEntity(
        userId: dto.userId,
        pastureId: dto.pastureId,
        status: dto.status,
      );
    }).toList();

    return _dao.syncUserPasture(list);
  }

  Future<void> updateUserPasture(List<int> pastureIds) {
    final userId = _authPreferences.getUserId();

    final userPastureEntityList = pastureIds
        .map((id) => UserPastureEntity(
              userId: userId!,
              pastureId: id,
              status: true,
            ))
        .toList();

    return _dao.updateUserPasture(userPastureEntityList);
  }
}
