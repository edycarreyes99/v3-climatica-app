import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/measurement_unit_entity.dart';

@dao
abstract class MeasurementUnitDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<MeasurementUnitEntity> measurementUnits);

  @Query('SELECT * FROM MeasurementUnit')
  Future<List<MeasurementUnitEntity>> getAll();

  @Query('DELETE FROM MeasurementUnit')
  Future<void> clear();

  @transaction
  Future<void> syncMeasurementUnit(
    List<MeasurementUnitEntity> measurementUnitsEntities,
  ) async {
    await clear();
    await insertAll(measurementUnitsEntities);
  }


  @Query('SELECT * FROM MeasurementUnit WHERE area = 1')
  Future<List<MeasurementUnitEntity>> getAllArea();

  @Query('SELECT * FROM MeasurementUnit WHERE measurementUnitId = :id')
  Future<MeasurementUnitEntity?> getById(int id);

  @Query('SELECT * FROM MeasurementUnit WHERE weight = 1')
  Future<List<MeasurementUnitEntity>> getAllWeight();
  
}
