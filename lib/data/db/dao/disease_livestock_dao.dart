import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_entity.dart';

@dao
abstract class DiseaseLivestockDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<DiseaseLivestockEntity> list);

  @Query('SELECT * FROM DiseaseLivestock')
  Future<List<DiseaseLivestockEntity>> getAll();

  @Query('SELECT * FROM DiseaseLivestock WHERE diseaseLivestockId = :id')
  Future<DiseaseLivestockEntity?> getById(int id);

  @Query('DELETE FROM DiseaseLivestock')
  Future<void> clear();

  @transaction
  Future<void> syncDiseaseLivestock(List<DiseaseLivestockEntity> list) async {
    await clear();
    await insertAll(list);
  }
}
