import 'package:v3_climatica_app/data/db/dao/pasture_use_dao.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_use_entity.dart';

class PastureUseRepository {
  final PastureUseDao _dao;

  PastureUseRepository(this._dao);

  Future<List<PastureUseEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncPastureUse(List<PastureUseEntity> list) async {
    return _dao.syncPastureUse(list);
  }

  Future<List<PastureUseEntity>> getPastureUseByPastureId(int pastureId) async {
    return _dao.getPastureUseByPastureId(pastureId);
  }
}
