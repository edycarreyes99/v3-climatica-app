import 'package:v3_climatica_app/data/db/dao/livestock_dao.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_entity.dart';

class LivestockRepository {
  final LivestockDao _dao;

  LivestockRepository(this._dao);

  Future<List<LivestockEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncLivestock(List<LivestockEntity> listLivestock) {
    return _dao.syncLivestock(listLivestock);
  }
}
