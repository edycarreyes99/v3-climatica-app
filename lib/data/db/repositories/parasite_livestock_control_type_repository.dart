import 'package:v3_climatica_app/data/db/dao/parasite_livestock_control_type_dao.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_livestock_control_type_entity.dart';

class ParasiteLivestockControlTypeRepository {
  final ParasiteLivestockControlTypeDao _dao;

  ParasiteLivestockControlTypeRepository(this._dao);

  Future<List<ParasiteLivestockControlTypeEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<void> syncParasiteLivestockControlType(
    List<ParasiteLivestockControlTypeEntity> list,
  ) async {
    await _dao.syncParasiteLivestockControlType(list);
  }
}
