import 'package:v3_climatica_app/data/db/dao/pasture_pasture_use_dao.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_pasture_use_entity.dart';

class PasturePastureUseRepository {
  final PasturePastureUseDao _dao;

  PasturePastureUseRepository(this._dao);

  Future<List<PasturePastureUseEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncPasturePastureUse(List<PasturePastureUseEntity> list) async {
    return _dao.syncPasturePastureUse(list);
  }

  Future<List<PasturePastureUseEntity>> getByPastureId(int pastureId) {
    return _dao.getByPastureId(pastureId);
  }
}
