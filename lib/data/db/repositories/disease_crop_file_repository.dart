import 'package:v3_climatica_app/data/db/dao/disease_crop_file_dao.dart';
import 'package:v3_climatica_app/data/db/entities/disease_crop_file_entity.dart';

class DiseaseCropFileRepository {
  final DiseaseCropFileDao _dao;

  DiseaseCropFileRepository(this._dao);

  Future<List<DiseaseCropFileEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<void> syncDiseaseCropFile(List<DiseaseCropFileEntity> list) async {
    await _dao.syncDiseaseCropFile(list);
  }

  Future<List<DiseaseCropFileEntity>>getAllByDiseaseCropId(int diseaseCropId) async {
    return await _dao.getAllByDiseaseCropId(diseaseCropId);
  }
}
