import 'package:v3_climatica_app/data/db/dao/pasture_manage_dao.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_manage_entity.dart';

class PastureManageRepository {
  final PastureManageDao _dao;

  PastureManageRepository(this._dao);

  Future<List<PastureManageEntity>> getAll() {
    return _dao.getAll();
  }

  Future<List<PastureManageEntity>> getByPastureId(int pastureId) {
    return _dao.getByPastureId(pastureId);
  }

  Future<void> syncPastureManage(List<PastureManageEntity> list) async {
    return _dao.syncPastureManage(list);
  }
}
