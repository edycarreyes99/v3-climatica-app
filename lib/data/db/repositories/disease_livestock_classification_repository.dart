import 'package:v3_climatica_app/data/db/dao/disease_livestock_classification_dao.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_classification_entity.dart';

class DiseaseLivestockClassificationRepository {
  final DiseaseLivestockClassificationDao _dao;

  DiseaseLivestockClassificationRepository(this._dao);

  Future<List<DiseaseLivestockClassificationEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<void> syncDiseaseLivestockClassification(
    List<DiseaseLivestockClassificationEntity> list,
  ) async {
    await _dao.syncDiseaseLivestockClassification(list);
  }
}
