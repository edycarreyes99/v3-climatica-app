import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_prevention_entity.dart';

@dao
abstract class DiseaseLivestockPreventionDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<DiseaseLivestockPreventionEntity> list);

  @Query('SELECT * FROM DiseaseLivestockPrevention')
  Future<List<DiseaseLivestockPreventionEntity>> getAll();

  @Query('SELECT * FROM DiseaseLivestockPrevention WHERE diseaseLivestockId = :diseaseLivestockId')
  Future<List<DiseaseLivestockPreventionEntity>> getByDiseaseLivestockId(int diseaseLivestockId);

  @Query('DELETE FROM DiseaseLivestockPrevention')
  Future<void> clear();

  @transaction
  Future<void> syncDiseaseLivestockPrevention(List<DiseaseLivestockPreventionEntity> list) async {
    await clear();
    await insertAll(list);
  }
}
