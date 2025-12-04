
import 'package:v3_climatica_app/data/db/repositories/measurement_unit_repository.dart';
import 'package:v3_climatica_app/domain/models/measurement_unit_model.dart';

class MeasurementUnitService {
  final MeasurementUnitRepository measurementUnitRepository;

  MeasurementUnitService({
    required this.measurementUnitRepository,
  });

  Future<List<MeasurementUnitModel>> loadMeasurementUnits() async {
    final measurementUnits = await measurementUnitRepository.getAll();

    return measurementUnits.map((e) => MeasurementUnitModel(
      measurementUnitId: e.measurementUnitId!,
      name: e.name,
      description: e.description,
      abbreviation: e.abbreviation,
      area: e.area,
      weight: e.weight,
      weather: e.weather
    )).toList();
  }
}