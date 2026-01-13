import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/livestock_birth_weight_entity.dart';

@dao
abstract class LivestockBirthWeightDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<LivestockBirthWeightEntity> items);

  @Query('SELECT * FROM LivestockBirthWeight')
  Future<List<LivestockBirthWeightEntity>> getAll();

  @Query('SELECT * FROM LivestockBirthWeight WHERE livestockId = :livestockId')
  Future<List<LivestockBirthWeightEntity>> getAllByLivestockId(int livestockId);

  @Query('DELETE FROM LivestockBirthWeight')
  Future<void> clear();

  @transaction
  Future<void> syncLivestockBirthWeight(List<LivestockBirthWeightEntity> items) async {
    await clear();
    await insertAll(items);
  }
}
