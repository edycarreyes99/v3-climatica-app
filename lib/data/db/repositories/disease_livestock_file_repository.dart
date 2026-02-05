import 'package:v3_climatica_app/data/db/dao/disease_livestock_file_dao.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_file_entity.dart';

class DiseaseLivestockFileRepository {
  final DiseaseLivestockFileDao _dao;

  DiseaseLivestockFileRepository(this._dao);

  Future<List<DiseaseLivestockFileEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<List<DiseaseLivestockFileEntity>> getByDiseaseLivestockId(int diseaseLivestockId) async {
    return await _dao.getByDiseaseLivestockId(diseaseLivestockId);
  }

  Future<void> syncDiseaseLivestockFile(List<DiseaseLivestockFileEntity> list) async {
    await _dao.syncDiseaseLivestockFile(list);
  }
}
