import 'package:v3_climatica_app/data/db/dao/disease_crop_dao.dart';
import 'package:v3_climatica_app/data/db/entities/disease_crop_entity.dart';

class DiseaseCropRepository {
  final DiseaseCropDao _dao;

  DiseaseCropRepository(this._dao);

  Future<List<DiseaseCropEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<void> syncDiseaseCrop(List<DiseaseCropEntity> list) async {
    await _dao.syncDiseaseCrop(list);
  }

  Future<DiseaseCropEntity?> getById(int diseaseCropId) {
    return _dao.getById(diseaseCropId);
  }
}
