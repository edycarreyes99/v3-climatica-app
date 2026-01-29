import 'package:v3_climatica_app/data/db/dao/parasite_file_dao.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_file_entity.dart';

class ParasiteFileRepository {
  final ParasiteFileDao _dao;

  ParasiteFileRepository(this._dao);

  Future<List<ParasiteFileEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<List<ParasiteFileEntity>> getAllByParasiteLivestockId(int parasiteLivestockId) async {
    return await _dao.getAllByParasiteLivestockId(parasiteLivestockId);
  }

  Future<void> syncParasiteFile(List<ParasiteFileEntity> list) async {
    await _dao.syncParasiteFile(list);
  }
}
