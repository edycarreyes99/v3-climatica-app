import 'package:v3_climatica_app/data/db/dao/farm_livestock_dao.dart';
import 'package:v3_climatica_app/data/db/entities/farm_livestock_entity.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_entity.dart';

class FarmLivestockRepository {
  final FarmLivestockDao _dao;

  FarmLivestockRepository(this._dao);

  Future<List<FarmLivestockEntity>> getAll() {
    final data = _dao.getAll();
    return data;
  }

  Future<void> syncFarmLivestock(List<FarmLivestockEntity> farmLivestock) {
    return _dao.syncFarmLivestock(farmLivestock);
  }

  Future<void> insertAll(List<FarmLivestockEntity> farmLivestock) {
    return _dao.insertAll(farmLivestock);
  }

  Future<List<LivestockEntity>> getFarmLivestockByFarmId(int farmId) {
    final data = _dao.getFarmLivestockByFarmId(farmId);
    return data;
  }
}
