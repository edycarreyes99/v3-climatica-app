import 'package:flutter/material.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/data/api/controllers/farm_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/farm/farm_insert_dto.dart';
import 'package:v3_climatica_app/data/api/dtos/farm/farm_update_dto.dart';
import 'package:v3_climatica_app/data/db/entities/farm_crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_livestock_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_pasture_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/event_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/farm_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/helpers/register_event_helper.dart';
import 'package:v3_climatica_app/domain/models/farm_model.dart';
import 'package:v3_climatica_app/domain/models/farm_selector_model.dart';
import 'package:v3_climatica_app/domain/models/register_event_model.dart';

class FarmService extends ChangeNotifier {
  final FarmRepository farmRepository;
  final FarmController farmController;
  final AuthPreferences authPreferences;
  final EventRepository eventRepository;

  FarmService({
    required this.farmRepository,
    required this.authPreferences,
    required this.farmController,
    required this.eventRepository,
  });

  Future<List<FarmModel>> loadFarm(int userId) async {
    final farmEntities = await farmRepository.getAllByUserId(userId);

    return farmEntities
        .map(
          (e) => FarmModel(
            farmId: e.farmId,
            latitude: e.latitude,
            longitude: e.longitude,
            name: e.name,
            plantingArea: e.plantingArea,
            measurementUnitId: e.measurementUnitId,
            departmentId: e.departmentId,
            departmentName: e.departmentName,
            userId: e.userId,
            uuid: e.uuid,
          ),
        )
        .toList();
  }

  Future<List<FarmSelectorModel>> loadSelectorFarms(int userId) async {
    final selectorEntities = await farmRepository.getSelectorFarms(userId);

    return selectorEntities
        .map(
          (e) => FarmSelectorModel(
            farmId: e.farmId,
            name: e.name,
            latitude: e.latitude,
            longitude: e.longitude,
            plantingArea: e.plantingArea,
            departmentName: e.departmentName,
            measurementUnitName: e.measurementUnitName,
            cropsNames: e.cropsNames,
          ),
        )
        .toList();
  }

  Future<FarmModel?> loadFarmById(int userId) async {
    final farm = await farmRepository.getById(userId);

    if (farm == null) {
      return null;
    }

    return FarmModel(
      farmId: farm.farmId,
      latitude: farm.latitude,
      longitude: farm.longitude,
      name: farm.name,
      plantingArea: farm.plantingArea,
      measurementUnitId: farm.measurementUnitId,
      departmentId: farm.departmentId,
      departmentName: farm.departmentName,
      userId: farm.userId,
      uuid: farm.uuid,
    );
  }

  Future<bool> insertFarm(
    FarmModel farmModel,
    List<int> farmCrops,
    List<int> farmLivestock,
    List<int> farmPastures,
  ) async {
    try {
      final userId = authPreferences.getUserId();
      if (userId == null) return false;

      final farmDto = FarmInsertDto(
        latitude: farmModel.latitude,
        longitude: farmModel.longitude,
        name: farmModel.name,
        plantingArea: farmModel.plantingArea,
        measurementUnitId: farmModel.measurementUnitId,
        departmentId: farmModel.departmentId,
        uuid: farmModel.uuid,
        farmCrops: farmCrops,
        farmLivestock: farmLivestock,
        farmPastures: farmPastures,
      );

      if (!await NetworkUtil.hasConnection()) return false;

      final remoteSaveResponse = await farmController.insert(farmDto);
      if (!remoteSaveResponse.success) return false;
      if (remoteSaveResponse.data == null) return false;
      if (remoteSaveResponse.errorCode != null) return false;

      final remoteFarmId = remoteSaveResponse.data!.farmId;

      final mapped = _mapToEntities(
        farmId: remoteFarmId,
        userId: userId,
        farmModel: farmModel,
        farmCrops: farmCrops,
        farmLivestock: farmLivestock,
        farmPastures: farmPastures,
      );

      await farmRepository.upsertFarm(
        farm: mapped.farm,
        farmcrops: mapped.crops,
        farmLivestock: mapped.livestock,
        farmPastures: mapped.pastures,
      );

      RegisterEventResult eventResult = RegisterEventHelper.mapToEntities(
        remoteSaveResponse.data?.registerEvent,
        userId,
      );

      await eventRepository.registerEvent(
        eventResult.userAchievementEvents,
        eventResult.userAchievements,
      );

      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateFarm(
    FarmModel farmModel,
    List<int> farmCrops,
    List<int> farmLivestock,
    List<int> farmPastures,
  ) async {
    try {
      final userId = authPreferences.getUserId();
      if (userId == null) return false;

      final farmId = farmModel.farmId;

      final farmDto = FarmUpdateDto(
        farmId: farmId,
        latitude: farmModel.latitude,
        longitude: farmModel.longitude,
        name: farmModel.name,
        plantingArea: farmModel.plantingArea,
        measurementUnitId: farmModel.measurementUnitId,
        departmentId: farmModel.departmentId,
        uuid: farmModel.uuid,
        farmCrops: farmCrops,
        farmLivestock: farmLivestock,
        farmPastures: farmPastures,
      );

      if (!await NetworkUtil.hasConnection()) return false;

      final remoteResponse = await farmController.update(farmDto);
      if (!remoteResponse.success) return false;
      if (remoteResponse.errorCode != null) return false;

      final mapped = _mapToEntities(
        farmId: farmId,
        userId: userId,
        farmModel: farmModel,
        farmCrops: farmCrops,
        farmLivestock: farmLivestock,
        farmPastures: farmPastures,
      );

      await farmRepository.upsertFarm(
        farm: mapped.farm,
        farmcrops: mapped.crops,
        farmLivestock: mapped.livestock,
        farmPastures: mapped.pastures,
      );

      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteFarm(int farmId) async {
    try {
      final userId = authPreferences.getUserId();
      if (userId == null) return false;

      if (!await NetworkUtil.hasConnection()) return false;

      final remoteResponse = await farmController.delete(farmId);
      if (!remoteResponse.success) return false;
      if (remoteResponse.errorCode != null) return false;

      await farmRepository.deleteFarm(farmId: farmId);

      return true;
    } catch (_) {
      return false;
    }
  }

  /// (farm, crops, livestock, pastures)
  ({
    FarmEntity farm,
    List<FarmCropEntity> crops,
    List<FarmLivestockEntity> livestock,
    List<FarmPastureEntity> pastures,
  })
  _mapToEntities({
    required int farmId,
    required int userId,
    required FarmModel farmModel,
    required List<int> farmCrops,
    required List<int> farmLivestock,
    required List<int> farmPastures,
  }) {
    final farm = FarmEntity(
      farmId: farmId,
      latitude: farmModel.latitude,
      longitude: farmModel.longitude,
      name: farmModel.name,
      plantingArea: farmModel.plantingArea,
      measurementUnitId: farmModel.measurementUnitId,
      departmentId: farmModel.departmentId,
      departmentName: farmModel.departmentName,
      userId: userId,
      uuid: farmModel.uuid,
    );

    final crops = farmCrops
        .map((c) => FarmCropEntity(farmId: farmId, cropId: c))
        .toList();

    final livestock = farmLivestock
        .map((l) => FarmLivestockEntity(farmId: farmId, livestockId: l))
        .toList();

    final pastures = farmPastures
        .map((p) => FarmPastureEntity(farmId: farmId, pastureId: p))
        .toList();

    return (farm: farm, crops: crops, livestock: livestock, pastures: pastures);
  }
}
