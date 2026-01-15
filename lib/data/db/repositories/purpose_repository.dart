import 'package:v3_climatica_app/data/db/dao/purpose_dao.dart';
import 'package:v3_climatica_app/data/db/entities/purpose_entity.dart';

class PurposeRepository {
  final PurposeDao _dao;

  PurposeRepository(this._dao);

  Future<List<PurposeEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<void> syncPurpose(List<PurposeEntity> purposeEntities) async {
    await _dao.syncPurpose(purposeEntities);
  }
}
