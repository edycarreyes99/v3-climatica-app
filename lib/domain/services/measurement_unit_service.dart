
import 'package:v3_climatica_app/data/db/repositories/measurement_unit_repository.dart';
import 'package:v3_climatica_app/domain/models/measurement_unit_model.dart';

class MeasurementUnitService {
  final MeasurementUnitRepository measurementUnitRepository;

  MeasurementUnitService({
    required this.measurementUnitRepository,
  });

  Future<List<MeasurementUnitModel>> loadMeasurementUnitsArea() async {
    final measurementUnits = await measurementUnitRepository.getAllArea();

    return measurementUnits.map((e) => MeasurementUnitModel(
      measurementUnitId: e.measurementUnitId,
      name: e.name,
      description: e.description,
      abbreviation: e.abbreviation,
      area: e.area,
      weight: e.weight,
      weather: e.weather
    )).toList();
  }

  Future<List<MeasurementUnitModel>> loadMeasurementUnitsWeight() async {
    final measurementUnits = await measurementUnitRepository.getAllWeight();

    return measurementUnits.map((e) => MeasurementUnitModel(
      measurementUnitId: e.measurementUnitId,
      name: e.name,
      description: e.description,
      abbreviation: e.abbreviation,
      area: e.area,
      weight: e.weight,
      weather: e.weather
    )).toList();
  }

  Future<MeasurementUnitModel?> getMeasurementUnitById(int id) async {
    final measurementUnit = await measurementUnitRepository.getById(id);
    if(measurementUnit == null) return null;
    return MeasurementUnitModel(
      measurementUnitId: measurementUnit.measurementUnitId,
      name: measurementUnit.name,
      description: measurementUnit.description,
      abbreviation: measurementUnit.abbreviation,
      area: measurementUnit.area,
      weight: measurementUnit.weight,
      weather: measurementUnit.weather
    );
  }


}
