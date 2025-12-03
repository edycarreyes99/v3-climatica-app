import 'package:v3_climatica_app/data/db/dao/farm_dao.dart';
import 'package:v3_climatica_app/data/db/entities/farm_entity.dart';

class FarmRepository {
  final FarmDao _dao;

  FarmRepository(this._dao);

  Future<List<FarmEntity>> getAll() {
    final data = _dao.getAll();
    return data;
  }

  Future<bool> insert(FarmEntity farm) async {
    final insert = await _dao.insert(farm);
    return insert != null;
  }

  Future<void> clear() {
    return _dao.clear();
  }

  Future<void> syncFarm(List<FarmEntity> farmList) {
    return _dao.syncFarm(farmList);
  }
}
