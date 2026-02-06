import 'package:v3_climatica_app/data/db/dao/farm_crop_dao.dart';
import 'package:v3_climatica_app/data/db/entities/crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_crop_entity.dart';

class FarmCropRepository {
  final FarmCropDao _dao;

  FarmCropRepository(this._dao);

  Future<List<FarmCropEntity>> getAll() {
    final data = _dao.getAll();
    return data;
  }

  Future<void> syncFarmCrop(List<FarmCropEntity> farmCrops) {
    return _dao.syncFarmCrop(farmCrops);
  }

  Future<void> insertAll(List<FarmCropEntity> farmCrops) {
    return _dao.insertAll(farmCrops);
  }

  Future<List<CropEntity>> getFarmCropByFarmId(int farmId) {
    final data = _dao.getFarmCropByFarmId(farmId);
    return data;
  }
}
