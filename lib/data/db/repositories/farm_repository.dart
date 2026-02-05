import 'package:v3_climatica_app/data/db/dao/farm_dao.dart';
import 'package:v3_climatica_app/data/db/entities/farm_entity.dart';

class FarmRepository {
  final FarmDao _dao;

  FarmRepository(this._dao);

  Future<int> insert(FarmEntity farm) async {
    return await _dao.insert(farm);
  }


  Future<void> syncFarm(List<FarmEntity> farms) {
    return _dao.syncFarm(farms);
  }

  Future<List<FarmEntity>> getAllByUserId(int userId) {
    return _dao.getAllByUserId(userId);
  }

  Future<FarmEntity?> getById(int userId) {
    return _dao.getById(userId);
  }
}
