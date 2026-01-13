import 'package:v3_climatica_app/data/db/dao/livestock_management_dao.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_management_entity.dart';

class LivestockManagementRepository {
  final LivestockManagementDao _dao;

  LivestockManagementRepository(this._dao);

  Future<List<LivestockManagementEntity>> getAll() => _dao.getAll();

  Future<List<LivestockManagementEntity>> getAllByLivestockId(int livestockId) =>
      _dao.getAllByLivestockId(livestockId);

  Future<void> syncLivestockManagement(List<LivestockManagementEntity> items) =>
      _dao.syncLivestockManagement(items);
}
