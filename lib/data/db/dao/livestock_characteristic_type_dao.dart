import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_characteristic_type_entity.dart';

@dao
abstract class LivestockCharacteristicTypeDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<LivestockCharacteristicTypeEntity> items);

  @Query('SELECT * FROM LivestockCharacteristicType')
  Future<List<LivestockCharacteristicTypeEntity>> getAll();

  @Query('DELETE FROM LivestockCharacteristicType')
  Future<void> clear();

  @transaction
  Future<void> syncLivestockCharacteristicType(
    List<LivestockCharacteristicTypeEntity> items,
  ) async {
    await clear();
    await insertAll(items);
  }
}
