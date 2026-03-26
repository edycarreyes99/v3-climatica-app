import 'package:v3_climatica_app/data/db/dao/technology_level_dao.dart';
import 'package:v3_climatica_app/data/db/entities/technology_level_entity.dart';

class TechnologyLevelRepository {
  final TechnologyLevelDao _dao;

  TechnologyLevelRepository(this._dao);

  Future<List<TechnologyLevelEntity>> getAll() => _dao.getAll();

  Future<TechnologyLevelEntity?> getById(int id) => _dao.getById(id);

  Future<void> syncTechnologyLevel(List<TechnologyLevelEntity> items) =>
      _dao.syncTechnologyLevel(items);
}
