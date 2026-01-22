import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_characteristic_entity.dart';

@dao
abstract class LivestockCharacteristicDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<LivestockCharacteristicEntity> items);

  @Query('SELECT * FROM LivestockCharacteristic')
  Future<List<LivestockCharacteristicEntity>> getAll();

  @Query('SELECT * FROM LivestockCharacteristic WHERE livestockId = :livestockId')
  Future<List<LivestockCharacteristicEntity>> getAllByLivestockId(int livestockId);

  @Query('DELETE FROM LivestockCharacteristic')
  Future<void> clear();

  @transaction
  Future<void> syncLivestockCharacteristic(List<LivestockCharacteristicEntity> items) async {
    await clear();
    await insertAll(items);
  }
}
