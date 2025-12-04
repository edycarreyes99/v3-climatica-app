import 'package:v3_climatica_app/data/db/dao/land_tenure_dao.dart';
import 'package:v3_climatica_app/data/db/entities/land_tenure_entity.dart';

class LandTenureRepository {
  final LandTenureDao _dao;

  LandTenureRepository(this._dao);

  Future<List<LandTenureEntity>> getAll() {
    final data = _dao.getAll();
    return data;
  }

  Future<bool> insert(LandTenureEntity landTenure) async {
    final insert = await _dao.insert(landTenure);
    return insert != null;
  }

  Future<void> clear() {
    return _dao.clear();
  }

  Future<void> syncLandTenure(List<LandTenureEntity> landTenuresEntities) {
    return _dao.syncLandTenure(landTenuresEntities);
  }

  Future<LandTenureEntity?> getById(int id) {
    return _dao.getById(id);
  }
}
