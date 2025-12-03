import 'package:flutter/cupertino.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/data/api/controllers/plot_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/plot/insert_plot.dart';
import 'package:v3_climatica_app/data/db/entities/plot_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/plot_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';
import 'package:v3_climatica_app/domain/models/plot_model.dart';

class PlotService extends ChangeNotifier {
  final PlotRepository plotRepository;
  final PlotController plotController;
  final AuthPreferences authPreferences;

  PlotService({
    required this.plotRepository,
    required this.authPreferences,
    required this.plotController,
  });

  Future<bool> insertPlot(InsertPlot plotToInsert) async {
    try {
      final userId = authPreferences.getUserId();
      if (userId == null) return false;

      final countryId = authPreferences.getCountryId();
      print('countryId is: $countryId');
      if (countryId == null) return false;

      final plotEntity = PlotEntity(
        latitude: plotToInsert.latitude,
        longitude: plotToInsert.longitude,
        name: plotToInsert.name,
        plantingArea: plotToInsert.plantingArea,
        unitOfMeasurement: plotToInsert.unitOfMeasurement,
        tenure: plotToInsert.tenure,
        departmentId: plotToInsert.departmentId,
        countryId: countryId,
        userId: userId,
        uuid: plotToInsert.uuid,
      );

      final localSaveResult = await plotRepository.insert(plotEntity);

      if (!localSaveResult) return false;

      if (await NetworkUtil.hasConnection()) {
        final remoteSaveResponse = await plotController.insert(plotToInsert);
        if (!remoteSaveResponse.success) return false;
        if (remoteSaveResponse.data == null) return false;
        if (remoteSaveResponse.errorCode != null) return false;
      } else {
        return false;
      }
      return true;
    } catch (e) {
      print('Error inserting plot: $e');
      return false;
    }
  }

  Future<List<PlotModel>> loadPlot() async {
    final plotEntities = await plotRepository.getAll();

    return plotEntities
        .map(
          (e) => PlotModel(
            plotId: e.plotId!,
            latitude: e.latitude,
            longitude: e.longitude,
            name: e.name,
            plantingArea: e.plantingArea,
            unitOfMeasurement: e.unitOfMeasurement,
            tenure: e.tenure,
            departmentId: e.departmentId!,
            countryId: e.countryId,
            userId: e.userId,
            uuid: e.uuid,
          ),
        )
        .toList();
  }
}
