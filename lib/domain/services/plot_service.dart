import 'package:floor/floor.dart';
import 'package:flutter/cupertino.dart';
import 'package:v3_climatica_app/core/utils/network_util.dart';
import 'package:v3_climatica_app/data/api/controllers/plot_controller.dart';
import 'package:v3_climatica_app/data/api/dtos/plot/insert_plot.dart';
import 'package:v3_climatica_app/data/db/entities/plot_entity.dart';
import 'package:v3_climatica_app/data/db/repositories/plot_repository.dart';
import 'package:v3_climatica_app/data/preferences/auth_preferences.dart';

class PlotService extends ChangeNotifier {
  final PlotRepository plotRepository;
  final PlotController plotController;
  final AuthPreferences authPreferences;
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  PlotService({
    required this.plotRepository,
    required this.authPreferences,
    required this.plotController,
  });

  Future<bool> insertPlot(InsertPlot insertPlot) async {
    // Only sync if user is marked as modified
    if (await NetworkUtil.hasConnection()) {
      final response = await plotController.insert(insertPlot);

      if (!response.success) return false;
      if (response.data == null) return false;
      if (response.errorCode != null) return false;

      final userId = authPreferences.getUserId();
      if (userId == null) return false;

      final countryId = authPreferences.getCountryId();
      if (countryId == null) return false;

      final plot = PlotEntity(
        plotId: response.data,
        latitude: insertPlot.latitude,
        longitude: insertPlot.longitude,
        name: insertPlot.name,
        plantingArea: insertPlot.plantingArea,
        unitOfMeasurement: insertPlot.unitOfMeasurement,
        tenure: insertPlot.tenure,
        departmentId: insertPlot.departmentId,
        countryId: countryId,
        userId: userId,
      );

      await plotRepository.insert(plot);
    } else {
      return false;
    }

    return true;
  }
}
