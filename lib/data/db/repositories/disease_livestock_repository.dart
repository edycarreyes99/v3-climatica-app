import 'package:v3_climatica_app/data/db/dao/disease_livestock_dao.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_entity.dart';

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
}
