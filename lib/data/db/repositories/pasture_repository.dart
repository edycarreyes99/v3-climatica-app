import 'package:v3_climatica_app/data/db/dao/pasture_dao.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_entity.dart';

class PastureRepository {
  final PastureDao _dao;

  PastureRepository(this._dao);

  Future<List<PastureEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncPasture(List<PastureEntity> list) async {
    return _dao.syncPasture(list);
  }

  Future<List<PastureEntity>> getPastureByUserId(int userId) {
    return _dao.getPastureByUserId(userId);
  }

  Future <PastureEntity?> getById(int pastureId) {
    return _dao.getById(pastureId);
  }
}
