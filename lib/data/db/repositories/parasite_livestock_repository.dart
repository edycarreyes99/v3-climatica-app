import 'package:v3_climatica_app/data/db/dao/parasite_livestock_dao.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_livestock_entity.dart';

class ParasiteLivestockRepository {
  final ParasiteLivestockDao _dao;

  ParasiteLivestockRepository(this._dao);

  Future<List<ParasiteLivestockEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<void> syncParasiteLivestock(List<ParasiteLivestockEntity> list) async {
    await _dao.syncParasiteLivestock(list);
  }

  Future<ParasiteLivestockEntity?> getById(int parasiteLivestockId) async {
    return await _dao.getById(parasiteLivestockId);
  }
}
