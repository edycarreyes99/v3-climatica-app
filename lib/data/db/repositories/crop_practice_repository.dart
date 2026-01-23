import 'package:v3_climatica_app/data/db/dao/crop_practice_dao.dart';
import 'package:v3_climatica_app/data/db/entities/crop_practice_entity.dart';

class CropPracticeRepository {
  final CropPracticeDao _dao;

  CropPracticeRepository(this._dao);

  Future<List<CropPracticeEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncCropPractice(List<CropPracticeEntity> list) async {
    return _dao.syncCropPractice(list);
  }

  Future<List<CropPracticeEntity>> getAllByCropId(int cropId) {
    return _dao.getAllByCropId(cropId);
  }
}
