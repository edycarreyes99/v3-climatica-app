import 'package:v3_climatica_app/data/db/dao/resilience_level_dao.dart';
import 'package:v3_climatica_app/data/db/entities/resilience_level_entity.dart';

class ResilienceLevelRepository {
  final ResilienceLevelDao _dao;

  ResilienceLevelRepository(this._dao);

  Future<ResilienceLevelEntity?> getById(int id) {
    return _dao.getById(id);
  }

  Future<List<ResilienceLevelEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncResilienceLevel(List<ResilienceLevelEntity> list) async {
    return _dao.syncResilienceLevel(list);
  }
}
