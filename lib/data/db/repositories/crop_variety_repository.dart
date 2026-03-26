import 'package:v3_climatica_app/data/db/dao/crop_variety_dao.dart';
import 'package:v3_climatica_app/data/db/entities/crop_variety_entity.dart';

class CropVarietyRepository {
  final CropVarietyDao _dao;

  CropVarietyRepository(this._dao);

  Future<List<CropVarietyEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncCropVariety(List<CropVarietyEntity> list) async {
    return _dao.syncCropVariety(list);
  }

  Future<List<CropVarietyEntity>> getAllByCropId(int cropId) {
    return _dao.getAllByCropId(cropId);
  }

  Future<CropVarietyEntity?> getById(int id) {
    return _dao.getById(id);
  }
}
