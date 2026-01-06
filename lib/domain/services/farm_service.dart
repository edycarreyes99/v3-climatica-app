import 'package:flutter/cupertino.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/data/api/controllers/farm_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/farm/farm_insert.dart';
import 'package:v3_climatica_app/data/db/entities/farm_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/farm_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/farm_model.dart';

class FarmService extends ChangeNotifier {
  final FarmRepository farmRepository;
  final FarmController farmController;
  final AuthPreferences authPreferences;

  FarmService({
    required this.farmRepository,
    required this.authPreferences,
    required this.farmController,
  });

  Future<bool> insertFarm(FarmInsert farmToInsert) async {
    try {
      final userId = authPreferences.getUserId();
      if (userId == null) return false;

      final farmEntity = FarmEntity(
        latitude: farmToInsert.latitude,
        longitude: farmToInsert.longitude,
        name: farmToInsert.name,
        plantingArea: farmToInsert.plantingArea,
        measurementUnitId: farmToInsert.measurementUnitId,
        landTenureId: farmToInsert.landTenureId,
        departmentId: farmToInsert.departmentId,
        userId: userId,
        uuid: farmToInsert.uuid,
      );

      final localFarmId = await farmRepository.insert(farmEntity);

      if (localFarmId == 0) return false;

      if (await NetworkUtil.hasConnection()) {
        final remoteSaveResponse = await farmController.insert(farmToInsert);
        if (!remoteSaveResponse.success) return false;
        if (remoteSaveResponse.data == null) return false;
        if (remoteSaveResponse.errorCode != null) return false;

        // Update local farm with remote farm ID
        final remoteFarmId = remoteSaveResponse.data!;
        await farmRepository.updateFarmId(remoteFarmId, localFarmId);
        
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
            departmentId: e.departmentId!,
            userId: e.userId,
            uuid: e.uuid,
          ),
        )
        .toList();
  }
}
