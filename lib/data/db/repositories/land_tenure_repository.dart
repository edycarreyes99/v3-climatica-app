import 'package:v3_climatica_app/data/db/dao/land_tenure_dao.dart';
import 'package:v3_climatica_app/data/db/entities/land_tenure_entity.dart';

class LandTenureRepository {
  final LandTenureDao _dao;

  LandTenureRepository(this._dao);

  Future<List<LandTenureEntity>> getAll() {
    final data = _dao.getAll();
    return data;
  }

  Future<void> syncLandTenure(List<LandTenureEntity> landTenuresEntities) {
    return _dao.syncLandTenure(landTenuresEntities);
  }
}
