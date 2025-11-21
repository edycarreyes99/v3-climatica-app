import 'package:v3_climatica_app/data/db/dao/crop_dao.dart';
import 'package:v3_climatica_app/data/db/entities/crop_entity.dart';

class CropRepository {
  final CropDao _dao;

  CropRepository(this._dao);

  Future<List<CropEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncCrop(List<CropEntity> listCrop) {
    return _dao.syncCrop(listCrop);
  }
}
