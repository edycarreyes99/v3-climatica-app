import 'package:v3_climatica_app/data/db/dao/farm_pasture_dao.dart';
import 'package:v3_climatica_app/data/db/entities/farm_pasture_entity.dart';

class FarmPastureRepository {
  final FarmPastureDao _dao;

  FarmPastureRepository(this._dao);

  Future<List<FarmPastureEntity>> getAll() {
    final data = _dao.getAll();
    return data;
  }

  Future<void> syncFarmPasture(List<FarmPastureEntity> farmPastures) {
    return _dao.syncFarmPasture(farmPastures);
  }

  Future<void> insertAll(List<FarmPastureEntity> farmPastures) {
    return _dao.insertAll(farmPastures);
  }
}
