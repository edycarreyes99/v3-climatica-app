import 'package:v3_climatica_app/data/db/dao/disease_livestock_transmission_dao.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_transmission_entity.dart';

class DiseaseLivestockTransmissionRepository {
  final DiseaseLivestockTransmissionDao _dao;

  DiseaseLivestockTransmissionRepository(this._dao);

  Future<List<DiseaseLivestockTransmissionEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<List<DiseaseLivestockTransmissionEntity>> getByDiseaseLivestockId(int diseaseLivestockId) async {
    return await _dao.getByDiseaseLivestockId(diseaseLivestockId);
  }

  Future<void> syncDiseaseLivestockTransmission(
    List<DiseaseLivestockTransmissionEntity> list,
  ) async {
    await _dao.syncDiseaseLivestockTransmission(list);
  }
}
