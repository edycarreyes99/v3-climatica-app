import 'package:v3_climatica_app/data/db/dao/disease_livestock_symptom_dao.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_symptom_entity.dart';

class DiseaseLivestockSymptomRepository {
  final DiseaseLivestockSymptomDao _dao;

  DiseaseLivestockSymptomRepository(this._dao);

  Future<List<DiseaseLivestockSymptomEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<List<DiseaseLivestockSymptomEntity>> getByDiseaseLivestockId(int diseaseLivestockId) async {
    return await _dao.getByDiseaseLivestockId(diseaseLivestockId);
  }

  Future<void> syncDiseaseLivestockSymptom(List<DiseaseLivestockSymptomEntity> list) async {
    await _dao.syncDiseaseLivestockSymptom(list);
  }
}
