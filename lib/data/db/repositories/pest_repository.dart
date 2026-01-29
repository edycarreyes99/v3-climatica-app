import 'package:v3_climatica_app/data/db/dao/pest_dao.dart';
import 'package:v3_climatica_app/data/db/entities/pest_entity.dart';

class PestRepository {
  final PestDao _dao;

  PestRepository(this._dao);

  Future<List<PestEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<void> syncPest(List<PestEntity> list) async {
    await _dao.syncPest(list);
  }

  Future<PestEntity?> getById(int pestId) async {
    return await _dao.getById(pestId);
  }
}
