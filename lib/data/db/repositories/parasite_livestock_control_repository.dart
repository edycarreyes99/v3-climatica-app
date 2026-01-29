import 'package:v3_climatica_app/data/db/dao/parasite_livestock_control_dao.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_livestock_control_entity.dart';

class ParasiteLivestockControlRepository {
  final ParasiteLivestockControlDao _dao;

  ParasiteLivestockControlRepository(this._dao);

  Future<List<ParasiteLivestockControlEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<List<ParasiteLivestockControlEntity>> getAllByParasiteLivestockId(int parasiteLivestockId) async {
    return await _dao.getAllByParasiteLivestockId(parasiteLivestockId);
  }

  Future<void> syncParasiteLivestockControl(List<ParasiteLivestockControlEntity> list) async {
    await _dao.syncParasiteLivestockControl(list);
  }
}
