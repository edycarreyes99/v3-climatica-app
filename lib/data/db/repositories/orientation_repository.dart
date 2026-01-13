import 'package:v3_climatica_app/data/db/dao/orientation_dao.dart';
import 'package:v3_climatica_app/data/db/entities/orientation_entity.dart';

class OrientationRepository {
  final OrientationDao _dao;

  OrientationRepository(this._dao);

  Future<List<OrientationEntity>> getAll() => _dao.getAll();

  Future<void> syncOrientation(List<OrientationEntity> items) => _dao.syncOrientation(items);
}
