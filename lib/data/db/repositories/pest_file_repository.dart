import 'package:v3_climatica_app/data/db/dao/pest_file_dao.dart';
import 'package:v3_climatica_app/data/db/entities/pest_file_entity.dart';

class PestFileRepository {
  final PestFileDao _dao;

  PestFileRepository(this._dao);

  Future<List<PestFileEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<void> syncPestFile(List<PestFileEntity> list) async {
    await _dao.syncPestFile(list);
  }

  Future<List<PestFileEntity>> getAllByPestId(int pestId) async {
    return await _dao.getAllByPestId(pestId);
  }
}
