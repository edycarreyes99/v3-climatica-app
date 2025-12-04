import 'package:flutter/cupertino.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/data/api/controllers/farm_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/farm/insert_farm.dart';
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

  Future<bool> insertFarm(InsertFarm farmToInsert) async {
    try {
      final userId = authPreferences.getUserId();
      if (userId == null) return false;

      final countryId = authPreferences.getCountryId();
      print('countryId is: $countryId');
      if (countryId == null) return false;

      final farmEntity = FarmEntity(
        latitude: farmToInsert.latitude,
        longitude: farmToInsert.longitude,
        name: farmToInsert.name,
        plantingArea: farmToInsert.plantingArea,
        measurementUnit: farmToInsert.measurementUnit,
        landTenure: farmToInsert.landTenure,
        departmentId: farmToInsert.departmentId,
        countryId: countryId,
        userId: userId,
        uuid: farmToInsert.uuid,
      );

      final localSaveResult = await farmRepository.insert(farmEntity);

      if (!localSaveResult) return false;

      if (await NetworkUtil.hasConnection()) {
        final remoteSaveResponse = await farmController.insert(farmToInsert);
        if (!remoteSaveResponse.success) return false;
        if (remoteSaveResponse.data == null) return false;
        if (remoteSaveResponse.errorCode != null) return false;
      } else {
        return false;
      }
      return true;
    } catch (e) {
      print('Error inserting farm: $e');
      return false;
    }
  }

  Future<List<FarmModel>> loadFarm() async {
    final farmEntities = await farmRepository.getAll();

    return farmEntities
        .map(
          (e) => FarmModel(
            farmId: e.farmId!,
            latitude: e.latitude,
            longitude: e.longitude,
            name: e.name,
            plantingArea: e.plantingArea,
            measurementUnit: e.measurementUnit,
            landTenure: e.landTenure,
            departmentId: e.departmentId!,
            countryId: e.countryId,
            userId: e.userId,
            uuid: e.uuid,
          ),
        )
        .toList();
  }
}
