import 'package:v3_climatica_app/data/db/dao/measurement_unit_dao.dart';
import 'package:v3_climatica_app/data/db/entities/measurement_unit_entity.dart';

class MeasurementUnitRepository {
  final MeasurementUnitDao _dao;

  MeasurementUnitRepository(this._dao);

  Future<List<MeasurementUnitEntity>> getAll() {
    final data = _dao.getAll();
    return data;
  }

  Future<void> syncMeasurementUnit(
    List<MeasurementUnitEntity> measurementUnitsEntities,
  ) {
    return _dao.syncMeasurementUnit(measurementUnitsEntities);
  }
}
