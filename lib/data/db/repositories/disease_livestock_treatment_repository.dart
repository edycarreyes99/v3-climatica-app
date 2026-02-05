import 'package:v3_climatica_app/data/db/dao/disease_livestock_treatment_dao.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_treatment_entity.dart';

class DiseaseLivestockTreatmentRepository {
  final DiseaseLivestockTreatmentDao _dao;

  DiseaseLivestockTreatmentRepository(this._dao);

  Future<List<DiseaseLivestockTreatmentEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<List<DiseaseLivestockTreatmentEntity>> getByDiseaseLivestockId(int diseaseLivestockId) async {
    return await _dao.getByDiseaseLivestockId(diseaseLivestockId);
  }

  Future<void> syncDiseaseLivestockTreatment(List<DiseaseLivestockTreatmentEntity> list) async {
    await _dao.syncDiseaseLivestockTreatment(list);
  }
}
