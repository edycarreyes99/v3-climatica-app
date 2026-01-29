import 'package:v3_climatica_app/data/db/dao/crop_disease_crop_dao.dart';
import 'package:v3_climatica_app/data/db/entities/crop_disease_crop_entity.dart';

class CropDiseaseCropRepository {
  final CropDiseaseCropDao _dao;

  CropDiseaseCropRepository(this._dao);

  Future<List<CropDiseaseCropEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<void> syncCropDiseaseCrop(List<CropDiseaseCropEntity> list) async {
    await _dao.syncCropDiseaseCrop(list);
  }

  Future<List<CropDiseaseCropEntity>> getAllByDiseaseCropId(int diseaseCropId) async {
    return await _dao.getAllByDiseaseCropId(diseaseCropId);
  }
}
