import 'package:v3_climatica_app/data/db/dao/crop_dao.dart';
import 'package:v3_climatica_app/data/db/entities/crop_entity.dart';

class CropRepository {
  final CropDao _dao;

  CropRepository(this._dao);

  Future<CropEntity?> getById(int cropId){
    return _dao.getById(cropId);
  }

  Future<List<CropEntity>> getAll() {
    return _dao.getAll();
  }

  Future<void> syncCrop(List<CropEntity> list) async {
    return _dao.syncCrop(list);
  }

  Future<List<CropEntity>> getCropByUserId(int userId) {
    return _dao.getCropByUserId(userId);
  }

  Future<List<CropEntity>> getAllMarketPrice() {
    return _dao.getAllMarketPrice();
  }

  Future<List<CropEntity>> getAllByIds(List<int> ids) async {
    return _dao.getAllByIds(ids);
  }

  Future<List<CropEntity>> getAllPlantedCrop(userId) async {
    return _dao.getPlantedCropByUserId(userId);
  }

  Future<List<CropEntity>> getPlantedCropByFarmId(int farmId) async {
    return _dao.getPlantedCropByFarmId(farmId);
  }
}
