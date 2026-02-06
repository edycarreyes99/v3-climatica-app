import 'package:v3_climatica_app/data/db/dao/disease_livestock_prevention_dao.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_prevention_entity.dart';

class DiseaseLivestockPreventionRepository {
  final DiseaseLivestockPreventionDao _dao;

  DiseaseLivestockPreventionRepository(this._dao);

  Future<List<DiseaseLivestockPreventionEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<List<DiseaseLivestockPreventionEntity>> getByDiseaseLivestockId(int diseaseLivestockId) async {
    return await _dao.getByDiseaseLivestockId(diseaseLivestockId);
  }

  Future<void> syncDiseaseLivestockPrevention(List<DiseaseLivestockPreventionEntity> list) async {
    await _dao.syncDiseaseLivestockPrevention(list);
  }
}
