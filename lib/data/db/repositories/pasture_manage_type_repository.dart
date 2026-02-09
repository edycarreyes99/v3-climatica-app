import 'package:v3_climatica_app/data/db/dao/pasture_manage_type_dao.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_manage_type_entity.dart';

class PastureManageTypeRepository {
  final PastureManageTypeDao _dao;

  PastureManageTypeRepository(this._dao);

  Future<List<PastureManageTypeEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncPastureManageType(List<PastureManageTypeEntity> list) async {
    return _dao.syncPastureManageType(list);
  }
}
