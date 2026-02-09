import 'package:v3_climatica_app/data/db/dao/pasture_cycle_dao.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_cycle_entity.dart';

class PastureCycleRepository {
  final PastureCycleDao _dao;

  PastureCycleRepository(this._dao);

  Future<List<PastureCycleEntity>> getAll() {
    return _dao.getAll();
  }

  Future<PastureCycleEntity?> getById(int pastureCycleId) {
    return _dao.getById(pastureCycleId);
  }

  Future<void> syncPastureCycle(List<PastureCycleEntity> list) async {
    return _dao.syncPastureCycle(list);
  }
}
