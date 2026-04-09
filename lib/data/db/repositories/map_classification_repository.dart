import 'package:v3_climatica_app/data/db/dao/map_classification_dao.dart';
import 'package:v3_climatica_app/data/db/entities/map_classification_entity.dart';

class MapClassificationRepository {
  final MapClassificationDao _dao;

  MapClassificationRepository(this._dao);

  Future<List<MapClassificationEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncMapClassifications(List<MapClassificationEntity> list) {
    return _dao.syncMapClassifications(list);
  }
}
