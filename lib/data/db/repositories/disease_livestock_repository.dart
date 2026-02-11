import 'package:v3_climatica_app/data/db/dao/disease_livestock_dao.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_entity.dart';
import 'package:v3_climatica_app/data/db/queries/farm_livestock_health_disease_query.dart';

class DiseaseLivestockRepository {
  final DiseaseLivestockDao _dao;

  DiseaseLivestockRepository(this._dao);

  Future<List<DiseaseLivestockEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<DiseaseLivestockEntity?> getById(int id) async {
    return await _dao.getById(id);
  }

  Future<void> syncDiseaseLivestock(List<DiseaseLivestockEntity> list) async {
    await _dao.syncDiseaseLivestock(list);
  }

  Future<dynamic> getAllByLivestockId(int livestockId) async {}

  Future<List<FarmLivestockHealthDiseaseQuery>> getFarmLivestockHealthDiseases() async {
    return await _dao.getFarmLivestockHealthDiseases();
  }
}
