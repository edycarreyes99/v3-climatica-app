import 'package:v3_climatica_app/data/db/dao/parasite_livestock_damage_dao.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_livestock_damage_entity.dart';

class ParasiteLivestockDamageRepository {
  final ParasiteLivestockDamageDao _dao;

  ParasiteLivestockDamageRepository(this._dao);

  Future<List<ParasiteLivestockDamageEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<List<ParasiteLivestockDamageEntity>> getAllByParasiteLivestockId(int parasiteLivestockId) async {
    return await _dao.getAllByParasiteLivestockId(parasiteLivestockId);
  }

  Future<void> syncParasiteLivestockDamage(List<ParasiteLivestockDamageEntity> list) async {
    await _dao.syncParasiteLivestockDamage(list);
  }
}
