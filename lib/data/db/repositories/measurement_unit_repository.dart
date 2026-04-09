import 'package:v3_climatica_app/data/db/dao/measurement_unit_dao.dart';
import 'package:v3_climatica_app/data/db/entities/measurement_unit_entity.dart';

class MeasurementUnitRepository {
  final MeasurementUnitDao _dao;

  MeasurementUnitRepository(this._dao);

  Future<List<MeasurementUnitEntity>> getAllArea() {
    final data = _dao.getAllArea();
    return data;
  }

  Future<List<MeasurementUnitEntity>> getAllWeight() {
    final data = _dao.getAllWeight();
    return data;
  }

  Future<MeasurementUnitEntity?> getById(int id) {
    return _dao.getById(id);
  }


  Future<void> syncMeasurementUnit(
    List<MeasurementUnitEntity> measurementUnitsEntities,
  ) {
    return _dao.syncMeasurementUnit(measurementUnitsEntities);
  }
}
