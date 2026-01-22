import 'package:v3_climatica_app/data/db/dao/livestock_productivity_dao.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_productivity_entity.dart';

class LivestockProductivityRepository {
  final LivestockProductivityDao _dao;

  LivestockProductivityRepository(this._dao);

  Future<List<LivestockProductivityEntity>> getAll() => _dao.getAll();

  Future<List<LivestockProductivityEntity>> getAllByLivestockId(int livestockId) =>
      _dao.getAllByLivestockId(livestockId);

  Future<void> syncLivestockProductivity(List<LivestockProductivityEntity> items) =>
      _dao.syncLivestockProductivity(items);
}
