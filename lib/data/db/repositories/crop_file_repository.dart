import 'package:v3_climatica_app/data/db/dao/crop_file_dao.dart';
import 'package:v3_climatica_app/data/db/entities/crop_file_entity.dart';

class CropFileRepository {
  final CropFileDao _dao;

  CropFileRepository(this._dao);

  Future<List<CropFileEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncCropFile(List<CropFileEntity> list) async {
    return _dao.syncCropFile(list);
  }

  Future<List<CropFileEntity>> getAllByCropId(int cropId) {
    return _dao.getAllByCropId(cropId);
  }
}
