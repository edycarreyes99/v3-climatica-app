import 'package:v3_climatica_app/data/db/dao/livestock_file_dao.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_file_entity.dart';

class LivestockFileRepository {
  final LivestockFileDao _dao;

  LivestockFileRepository(this._dao);

  Future<List<LivestockFileEntity>> getAll() => _dao.getAll();

  Future<List<LivestockFileEntity>> getAllByLivestockId(int livestockId) =>
      _dao.getAllByLivestockId(livestockId);

  Future<void> syncLivestockFile(List<LivestockFileEntity> list) => _dao.syncLivestockFile(list);
}
