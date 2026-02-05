import 'package:flutter/cupertino.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/data/api/controllers/farm_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/farm/farm_insert.dart';
import 'package:v3_climatica_app/data/db/entities/farm_crop_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_livestock_entity.dart';
import 'package:v3_climatica_app/data/db/entities/farm_pasture_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/farm_crop_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/farm_livestock_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/farm_pasture_repository.dart';
import 'package:v3_climatica_app/data/db/repositories/farm_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/farm_model.dart';

class FarmService extends ChangeNotifier {
  final FarmRepository farmRepository;
  final FarmCropRepository farmCropRepository;
  final FarmLivestockRepository farmLivestockRepository;
  final FarmPastureRepository farmPastureRepository;
  final FarmController farmController;
  final AuthPreferences authPreferences;

  FarmService({
    required this.farmRepository,
    required this.farmCropRepository,
    required this.farmLivestockRepository,
    required this.farmPastureRepository,
    required this.authPreferences,
    required this.farmController,
  });

  Future<bool> insertFarm(FarmInsert farmToInsert) async {
    try {
      final userId = authPreferences.getUserId();
      if (userId == null) return false;

      if (await NetworkUtil.hasConnection()) {
        final remoteSaveResponse = await farmController.insert(farmToInsert);
        if (!remoteSaveResponse.success) return false;
        if (remoteSaveResponse.data == null) return false;
        if (remoteSaveResponse.errorCode != null) return false;

        final remoteFarmId = remoteSaveResponse.data!;

        List<FarmCropEntity> farmCropsEntities = farmToInsert.farmCrops
            .map((fm) => FarmCropEntity(farmId: remoteFarmId, cropId: fm))
            .toList();
        List<FarmLivestockEntity> farmCLivestockEntities = farmToInsert
            .farmLivestock
            .map(
              (fl) =>
                  FarmLivestockEntity(farmId: remoteFarmId, livestockId: fl),
            )
            .toList();
        List<FarmPastureEntity> farmPastureEntities = farmToInsert.farmPastures
            .map((fp) => FarmPastureEntity(farmId: remoteFarmId, pastureId: fp))
            .toList();

        final farmEntity = FarmEntity(
          farmId: remoteFarmId,
          latitude: farmToInsert.latitude,
          longitude: farmToInsert.longitude,
          name: farmToInsert.name,
          plantingArea: farmToInsert.plantingArea,
          measurementUnitId: farmToInsert.measurementUnitId,
          landTenureId: farmToInsert.landTenureId,
          departmentId: farmToInsert.departmentId,
          departmentName: farmToInsert.departamentName,
          userId: userId,
          uuid: farmToInsert.uuid,
        );

        await farmRepository.insert(farmEntity);
        await farmCropRepository.insertAll(farmCropsEntities);
        await farmLivestockRepository.insertAll(farmCLivestockEntities);
        await farmPastureRepository.insertAll(farmPastureEntities);

      } else {
        return false;
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<List<FarmModel>> loadFarm(int userId) async {
    final farmEntities = await farmRepository.getAllByUserId(userId);

    return farmEntities
        .map(
          (e) => FarmModel(
            farmId: e.farmId!,
            latitude: e.latitude,
            longitude: e.longitude,
            name: e.name,
            plantingArea: e.plantingArea,
            measurementUnitId: e.measurementUnitId,
            landTenureId: e.landTenureId,
            departmentId: e.departmentId,
            departmentName: e.departmentName,
            userId: e.userId,
            uuid: e.uuid,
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
      farmId: farm.farmId!,
      latitude: farm.latitude,
      longitude: farm.longitude,
      name: farm.name,
      plantingArea: farm.plantingArea,
      measurementUnitId: farm.measurementUnitId,
      landTenureId: farm.landTenureId,
      departmentId: farm.departmentId,
      departmentName: farm.departmentName,
      userId: farm.userId,
      uuid: farm.uuid,
    );
  }

  Future<bool> updateFarm(FarmInsert farmToInsert) async {
    try {
      final userId = authPreferences.getUserId();
      if (userId == null) return false;

      if (await NetworkUtil.hasConnection()) {
        final remoteSaveResponse = await farmController.insert(farmToInsert);
        if (!remoteSaveResponse.success) return false;
        if (remoteSaveResponse.data == null) return false;
        if (remoteSaveResponse.errorCode != null) return false;

        final remoteFarmId = remoteSaveResponse.data!;

        List<FarmCropEntity> farmCropsEntities = farmToInsert.farmCrops
            .map((fm) => FarmCropEntity(farmId: remoteFarmId, cropId: fm))
            .toList();
        List<FarmLivestockEntity> farmCLivestockEntities = farmToInsert
            .farmLivestock
            .map(
              (fl) =>
                  FarmLivestockEntity(farmId: remoteFarmId, livestockId: fl),
            )
            .toList();
        List<FarmPastureEntity> farmPastureEntities = farmToInsert.farmPastures
            .map((fp) => FarmPastureEntity(farmId: remoteFarmId, pastureId: fp))
            .toList();

        final farmEntity = FarmEntity(
          farmId: remoteFarmId,
          latitude: farmToInsert.latitude,
          longitude: farmToInsert.longitude,
          name: farmToInsert.name,
          plantingArea: farmToInsert.plantingArea,
          measurementUnitId: farmToInsert.measurementUnitId,
          landTenureId: farmToInsert.landTenureId,
          departmentId: farmToInsert.departmentId,
          departmentName: farmToInsert.departamentName,
          userId: userId,
          uuid: farmToInsert.uuid,
        );

        await farmRepository.insert(farmEntity);
        await farmCropRepository.insertAll(farmCropsEntities);
        await farmLivestockRepository.insertAll(farmCLivestockEntities);
        await farmPastureRepository.insertAll(farmPastureEntities);

        
      } else {
        return false;
      }
      return true;
    } catch (e) {
      return false;
    }
  }


}
