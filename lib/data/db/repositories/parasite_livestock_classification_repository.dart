import 'package:v3_climatica_app/data/db/dao/parasite_livestock_classification_dao.dart';
import 'package:v3_climatica_app/data/db/entities/parasite_livestock_classification_entity.dart';

class ParasiteLivestockClassificationRepository {
  final ParasiteLivestockClassificationDao _dao;

  ParasiteLivestockClassificationRepository(this._dao);

  Future<List<ParasiteLivestockClassificationEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<void> syncParasiteLivestockClassification(
    List<ParasiteLivestockClassificationEntity> list,
  ) async {
    await _dao.syncParasiteLivestockClassification(list);
  }
}
