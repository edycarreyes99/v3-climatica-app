import 'package:v3_climatica_app/data/db/dao/farm_dao.dart';
import 'package:v3_climatica_app/data/db/entities/farm_crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_livestock_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_pasture_entity.dart';
import 'package:v3_climatica_app/data/db/queries/farm_livestock_productivity_query.dart';
import 'package:v3_climatica_app/data/db/queries/farm_pasture_performance_query.dart';
import 'package:v3_climatica_app/data/db/queries/farm_selector_query.dart';

class FarmRepository {
  final FarmDao _dao;

  FarmRepository(this._dao);

  Future<void> syncFarm(List<FarmEntity> farms) {
    return _dao.syncFarm(farms);
  }

  Future<List<FarmEntity>> getAllByUserId(int userId) {
    return _dao.getAllByUserId(userId);
  }

  Future<FarmEntity?> getById(int userId) {
    return _dao.getById(userId);
  }

  Future<void> upsertFarm({
    required FarmEntity farm,
    required List<FarmCropEntity> farmcrops,
    required List<FarmLivestockEntity> farmLivestock,
    required List<FarmPastureEntity> farmPastures,
  }) async {
    _dao.upsertFarmTransation(farm, farmcrops, farmLivestock, farmPastures);
  }

  Future<void> deleteFarm({required int farmId}) async {
    _dao.deleteFarm(farmId);
  }

  Future<List<FarmLivestockProductivityQuery>> getLivestockProductivity() async {
    return _dao.getLivestockProductivity();
  }

  Future<List<FarmPasturePerformanceQuery>> getFarmPasturePerformance() async {
    return _dao.getFarmPasturePerformance();
  }

  Future<List<FarmSelectorQuery>> getSelectorFarms(int userId) async {
    return _dao.getSelectorFarms(userId);
  }
}
