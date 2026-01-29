import 'package:v3_climatica_app/data/db/dao/pest_crop_dao.dart';
import 'package:v3_climatica_app/data/db/entities/pest_crop_entity.dart';

class PestCropRepository {
  final PestCropDao _dao;

  PestCropRepository(this._dao);

  Future<List<PestCropEntity>> getAll() async {
    return await _dao.getAll();
  }

  Future<void> syncPestCrop(List<PestCropEntity> list) async {
    await _dao.syncPestCrop(list);
  }

  Future<List<PestCropEntity>> getAllByPestId(int pestId) async {
    return await _dao.getAllByPestId(pestId);
  }
}
