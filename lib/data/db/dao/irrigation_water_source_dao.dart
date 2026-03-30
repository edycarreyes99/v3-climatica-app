import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/irrigation_water_source_entity.dart';

@dao
abstract class IrrigationWaterSourceDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<IrrigationWaterSourceEntity> items);

  @Query('SELECT * FROM IrrigationWaterSource')
  Future<List<IrrigationWaterSourceEntity>> getAll();

  @Query('SELECT * FROM IrrigationWaterSource WHERE irrigationWaterSourceId = :id')
  Future<IrrigationWaterSourceEntity?> getById(int id);

  @Query('DELETE FROM IrrigationWaterSource')
  Future<void> clear();

  @transaction
  Future<void> syncIrrigationWaterSource(List<IrrigationWaterSourceEntity> items) async {
    await clear();
    await insertAll(items);
  }
}
