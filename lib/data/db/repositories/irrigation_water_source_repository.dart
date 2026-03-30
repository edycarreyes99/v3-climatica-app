import 'package:v3_climatica_app/data/db/dao/irrigation_water_source_dao.dart';
import 'package:v3_climatica_app/data/db/entities/irrigation_water_source_entity.dart';

class IrrigationWaterSourceRepository {
  final IrrigationWaterSourceDao _dao;

  IrrigationWaterSourceRepository(this._dao);

  Future<List<IrrigationWaterSourceEntity>> getAll() => _dao.getAll();

  Future<IrrigationWaterSourceEntity?> getById(int id) => _dao.getById(id);

  Future<void> syncIrrigationWaterSource(List<IrrigationWaterSourceEntity> items) =>
      _dao.syncIrrigationWaterSource(items);
}
