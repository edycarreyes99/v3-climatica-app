import 'package:floor/floor.dart';
import 'package:v3_climatica_app/data/db/entities/disease_livestock_treatment_entity.dart';

@dao
abstract class DiseaseLivestockTreatmentDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertAll(List<DiseaseLivestockTreatmentEntity> list);

  @Query('SELECT * FROM DiseaseLivestockTreatment')
  Future<List<DiseaseLivestockTreatmentEntity>> getAll();

  @Query('SELECT * FROM DiseaseLivestockTreatment WHERE diseaseLivestockId = :diseaseLivestockId')
  Future<List<DiseaseLivestockTreatmentEntity>> getByDiseaseLivestockId(int diseaseLivestockId);

  @Query('DELETE FROM DiseaseLivestockTreatment')
  Future<void> clear();

  @transaction
  Future<void> syncDiseaseLivestockTreatment(List<DiseaseLivestockTreatmentEntity> list) async {
    await clear();
    await insertAll(list);
  }
}
