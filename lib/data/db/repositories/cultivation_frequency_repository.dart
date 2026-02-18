import 'package:v3_climatica_app/data/db/dao/cultivation_frequency_dao.dart';
import 'package:v3_climatica_app/data/db/entities/cultivation_frequency_entity.dart';

class CultivationFrequencyRepository {
  final CultivationFrequencyDao _dao;

  CultivationFrequencyRepository(this._dao);

  Future<List<CultivationFrequencyEntity>> getAll() {
    return _dao.getAll();
  }

  Future<CultivationFrequencyEntity?> getById(int id) {
    return _dao.getById(id);
  }

  Future<void> syncCultivationFrequency(List<CultivationFrequencyEntity> list) {
    return _dao.syncCultivationFrequency(list);
  }
}
