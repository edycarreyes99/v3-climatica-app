import 'package:v3_climatica_app/data/db/dao/pasture_file_dao.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_file_entity.dart';

class PastureFileRepository {
  final PastureFileDao _dao;

  PastureFileRepository(this._dao);

  Future<List<PastureFileEntity>> getAll() {
    return _dao.getAll();
  }

  Future<List<PastureFileEntity>> getByPastureId(int pastureId) {
    return _dao.getByPastureId(pastureId);
  }

  Future<void> syncPastureFile(List<PastureFileEntity> list) async {
    return _dao.syncPastureFile(list);
  }
}
