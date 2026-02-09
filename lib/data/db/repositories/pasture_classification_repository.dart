import 'package:v3_climatica_app/data/db/dao/pasture_classification_dao.dart';
import 'package:v3_climatica_app/data/db/entities/pasture_classification_entity.dart';

class PastureClassificationRepository {
  final PastureClassificationDao _dao;

  PastureClassificationRepository(this._dao);

  Future<List<PastureClassificationEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncPastureClassification(List<PastureClassificationEntity> list) async {
    return _dao.syncPastureClassification(list);
  }

  Future<PastureClassificationEntity?> getById(int pastureClassificationId) async {
    return _dao.getById(pastureClassificationId);
  }
}
